import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/cart_provider.dart';
import 'package:doan_lttdd/provider/auth_provider.dart';
import 'package:doan_lttdd/provider/order_provider.dart';
import 'package:doan_lttdd/provider/order_admin_provider.dart';
import 'package:doan_lttdd/screens/orders_screen.dart';
import 'package:doan_lttdd/models/order_model.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = 'COD';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user != null) {
      _fullNameController.text = user.name;
      _phoneController.text = user.phone ?? '';
      _addressController.text = user.address ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final orderAdminProvider = Provider.of<OrderAdminProvider>(context, listen: false);

      if (authProvider.user == null) {
        throw Exception('Vui lòng đăng nhập');
      }

      if (cartProvider.items.isEmpty) {
        throw Exception('Giỏ hàng trống');
      }

      final totalAmount = cartProvider.totalPrice;
      final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch}';

      final orderItems = cartProvider.items.map((item) => OrderItem(
        productId: item.productId,
        productName: item.name,
        quantity: item.quantity,
        price: item.price,
        imageUrl: item.imageUrl ?? '',
      )).toList();

      final order = Order(
        id: orderId,
        userId: authProvider.user!.id,
        fullName: _fullNameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        totalAmount: totalAmount,
        status: OrderStatus.confirmed,
        paymentMethod: _paymentMethod,
        createdAt: DateTime.now(),
        items: orderItems,
      );

      print('✅ Tạo đơn hàng: $orderId');

      // Lưu cho User
      orderProvider.addOrder(order);

      // Lưu cho Admin
      orderAdminProvider.addOrder(order);

      // Xóa giỏ hàng
      await cartProvider.clearCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đặt hàng thành công!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
        (route) => route.isFirst,
      );
    } catch (e) {
      print('❌ Checkout Error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đặt hàng thất bại: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final totalAmount = cartProvider.totalPrice;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Shipping Information, Payment Method, Order Summary giữ nguyên như cũ
            // (Bạn có thể giữ nguyên phần build từ code cũ của bạn)

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Shipping Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(controller: _fullNameController, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)), validator: (value) => value?.isEmpty ?? true ? 'Vui lòng nhập tên' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)), keyboardType: TextInputType.phone, validator: (value) => value?.isEmpty ?? true ? 'Vui lòng nhập số điện thoại' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Shipping Address', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)), maxLines: 3, validator: (value) => value?.isEmpty ?? true ? 'Vui lòng nhập địa chỉ' : null),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Payment Method (giữ nguyên)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    RadioListTile(title: const Text('Cash on Delivery (COD)'), value: 'COD', groupValue: _paymentMethod, onChanged: (value) => setState(() => _paymentMethod = value!)),
                    RadioListTile(title: const Text('Credit Card'), value: 'Credit Card', groupValue: _paymentMethod, onChanged: (value) => setState(() => _paymentMethod = value!)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Order Summary (giữ nguyên)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total'), Text('${totalAmount.toStringAsFixed(0)} ₫', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red))]),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _placeOrder,
                child: _isProcessing ? const CircularProgressIndicator(color: Colors.white) : const Text('Đặt hàng', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}