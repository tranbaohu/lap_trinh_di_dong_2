import 'package:flutter/material.dart';
import 'package:doan_lttdd/models/product_model.dart';
 
class ProductAdminProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  Product? _selectedProduct;
 
  // Getters
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Product? get selectedProduct => _selectedProduct;
 
  ProductAdminProvider() {
    _init();
  }
 
  Future<void> _init() async {
    await fetchProducts();
  }
 
  /// Fetch all products (for demo - using mock data)
  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      // For web demo, use mock data
      _products = [
        Product(
          id: 'p1',
          name: 'iPhone 15 Pro',
          description: 'Điện thoại Apple iPhone 15 Pro, hiệu năng mạnh mẽ.',
          price: 25990000.0,
          discountPrice: 23990000.0,
          category: 'Electronics',
          images: ['https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=600'],
          stock: 20,
          rating: 4.8,
          soldCount: 120,
          brand: 'Apple',
        ),
        Product(
          id: 'p2',
          name: 'Samsung Galaxy S24',
          description: 'Điện thoại Samsung Galaxy S24 màn hình đẹp, pin tốt.',
          price: 21990000.0,
          discountPrice: 19990000.0,
          category: 'Electronics',
          images: ['https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=600'],
          stock: 30,
          rating: 4.7,
          soldCount: 98,
          brand: 'Samsung',
        ),
        Product(
          id: 'p3',
          name: 'Áo thun nam basic',
          description: 'Áo thun cotton form rộng, dễ phối đồ.',
          price: 199000.0,
          discountPrice: 149000.0,
          category: 'Fashion',
          images: ['https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600'],
          stock: 100,
          rating: 4.5,
          soldCount: 300,
          brand: 'Local Brand',
        ),
      ];
 
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to fetch products: $e';
      print('Fetch products error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Get product by id
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }
 
  /// Select product for detail view
  void selectProduct(Product product) {
    _selectedProduct = product;
    notifyListeners();
  }
 
  /// Add new product
  Future<bool> addProduct({
    required String name,
    required String description,
    required double price,
    double? discountPrice,
    required String category,
    required String brand,
    required int stock,
    List<String>? images,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      if (name.isEmpty || description.isEmpty) {
        _errorMessage = 'Name and description are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      if (price <= 0) {
        _errorMessage = 'Price must be greater than 0';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Create new product
      final newProduct = Product(
        id: 'p${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        description: description,
        price: price,
        discountPrice: discountPrice,
        category: category,
        images: images ?? [],
        stock: stock,
        rating: 0.0,
        soldCount: 0,
        brand: brand,
      );
 
      _products.add(newProduct);
      _errorMessage = null;
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add product: $e';
      print('Add product error: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Update product
  Future<bool> updateProduct({
    required String productId,
    required String name,
    required String description,
    required double price,
    required double discountPrice,
    required String category,
    required String brand,
    required int stock,
    String? images,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      if (name.isEmpty || description.isEmpty) {
        _errorMessage = 'Name and description are required';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      if (price <= 0) {
        _errorMessage = 'Price must be greater than 0';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Find product index
      final index = _products.indexWhere((product) => product.id == productId);
      if (index == -1) {
        _errorMessage = 'Product not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      // Update product
      final product = _products[index];
      product.name = name;
      product.description = description;
      product.price = price;
      product.discountPrice = discountPrice;
      product.category = category;
      product.brand = brand;
      product.stock = stock;
      if (images != null) {
        product.images = [images];
      }
 
      _products[index] = product;
      _selectedProduct = product;
      _errorMessage = null;
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update product: $e';
      print('Update product error: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Delete product
  Future<bool> deleteProduct(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
 
    try {
      final index = _products.indexWhere((product) => product.id == productId);
      if (index == -1) {
        _errorMessage = 'Product not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }
 
      _products.removeAt(index);
      _selectedProduct = null;
      _errorMessage = null;
 
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete product: $e';
      print('Delete product error: $e');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
 
  /// Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}