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

      // TRÁNH LỖI VOID: Lấy danh sách các CartItem một cách an toàn
      dynamic dynamicItems = cartProvider.items;
      List<dynamic> rawCartList = [];

      if (dynamicItems is Map) {
        rawCartList = dynamicItems.values.toList();
      } else if (dynamicItems is List) {
        rawCartList = dynamicItems;
      } else {
        throw Exception('Cấu trúc dữ liệu giỏ hàng (CartProvider.items) không hợp lệ.');
      }

      if (rawCartList.isEmpty) {
        throw Exception('Giỏ hàng trống');
      }

      // Tự động tính toán tổng tiền dựa trên vòng lặp danh sách thô (Tránh lỗi getter void/không định nghĩa)
      double calculatedTotalAmount = 0.0;
      for (var item in rawCartList) {
        final double price = (item.price as num).toDouble();
        final int quantity = item.quantity as int;
        calculatedTotalAmount += price * quantity;
      }

      final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch}';

      // Chuyển đổi dữ liệu sang danh sách OrderItem của hóa đơn hệ thống
      final List<OrderItem> orderItems = rawCartList.map((item) {
        return OrderItem(
          productId: item.productId.toString(),
          productName: item.name.toString(), // Lấy thuộc tính tên mặt hàng (.name)
          quantity: item.quantity as int,
          price: (item.price as num).toDouble(),
          imageUrl: item.imageUrl?.toString() ?? '',
        );
      }).toList();

      // Khởi tạo hóa đơn mới với trạng thái Chờ xác nhận (pending) gửi lên cho Admin
      final order = Order(
        id: orderId,
        userId: authProvider.user!.id,
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        totalAmount: calculatedTotalAmount,
        status: OrderStatus.pending, // Đồng bộ luồng hóa đơn chưa thanh toán
        paymentMethod: _paymentMethod,
        createdAt: DateTime.now(),
        items: orderItems,
      );

      print('✅ Tiến hành lưu đơn hàng: $orderId');

      // 1. Lưu hóa đơn vào DB SQLite local của User
      await orderProvider.createOrder(order);

      // 2. Yêu cầu Admin reload dữ liệu mới lập tức từ database
      await orderAdminProvider.fetchAllOrders();

      // 3. Xóa sạch giỏ hàng (Xóa bỏ từ khóa 'await' nếu hàm của bạn trả về void để tránh lỗi)
      cartProvider.clearCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Đặt hàng thành công! Vui lòng chờ Admin xác nhận thanh toán.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Chuyển hướng màn hình
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
            (route) => route.isFirst,
      );
    } catch (e) {
      print('❌ Lỗi Checkout: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đặt hàng thất bại: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Khối thông tin khách hàng nhận hàng
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Shipping Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                      validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập họ tên' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập số điện thoại' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(labelText: 'Shipping Address', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)),
                      maxLines: 2,
                      validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập địa chỉ nhận hàng' : null,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Khối chọn phương thức thanh toán
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    RadioListTile<String>(title: const Text('Cash on Delivery (COD)'), value: 'COD', groupValue: _paymentMethod, onChanged: (value) => setState(() => _paymentMethod = value!)),
                    RadioListTile<String>(title: const Text('Credit Card'), value: 'Credit Card', groupValue: _paymentMethod, onChanged: (value) => setState(() => _paymentMethod = value!)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Khối hiển thị Tổng Tiền tự động lắng nghe bằng Consumer để loại bỏ lỗi void hoàn toàn
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount', style: TextStyle(fontSize: 15)),
                        Consumer<CartProvider>(
                          builder: (context, cart, child) {
                            double total = 0.0;
                            dynamic itemsData = cart.items;
                            List<dynamic> list = [];

                            if (itemsData is Map) {
                              list = itemsData.values.toList();
                            } else if (itemsData is List) {
                              list = itemsData;
                            }

                            for (var element in list) {
                              total += (element.price as num).toDouble() * (element.quantity as int);
                            }

                            return Text(
                              '${total.toStringAsFixed(0)} ₫',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Nút bấm Tiến Hành Xác Nhận Mua Hàng
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isProcessing ? null : _placeOrder,
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Đặt hàng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}