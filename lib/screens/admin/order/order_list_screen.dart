import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/order_admin_provider.dart';
import 'package:doan_lttdd/models/order_model.dart';

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({Key? key}) : super(key: key);

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrderAdminProvider>().fetchAllOrders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
        backgroundColor: Colors.transparent, // Làm trong suốt AppBar
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.purpleAccent, // Chuyển tiêu đề sang màu Tím Neon sáng
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: Colors.purpleAccent),
      ),
      body: Consumer<OrderAdminProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('Chưa có đơn hàng nào', style: TextStyle(fontSize: 18)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchAllOrders(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.orders.length,
              itemBuilder: (context, index) {
                final order = provider.orders[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header - ID & Trạng thái đơn hàng
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Đơn hàng #${order.id}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Chip(
                              label: Text(order.status.displayName),
                              backgroundColor: order.status.color.withOpacity(0.15),
                              labelStyle: TextStyle(
                                color: order.status.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const Divider(),

                        // Thông tin khách hàng nhận hàng
                        Text(
                          'Khách hàng: ${order.fullName ?? 'Chưa cập nhật'}', 
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text('SĐT: ${order.phone ?? 'Chưa có'}'),
                        Text('Địa chỉ: ${order.address ?? 'Chưa có'}'),
                        const SizedBox(height: 8),

                        // Tổng tiền đơn hàng (Đã bọc an toàn Null-Safety)
                        Text(
                          'Tổng tiền: ${(order.totalAmount ?? 0).toStringAsFixed(0)} ₫',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Danh sách chi tiết sản phẩm trong đơn hàng
                        const Text('Sản phẩm:', style: TextStyle(fontWeight: FontWeight.bold)),
                        ...order.items.map((item) {
                          final double itemPrice = item.price ?? 0;
                          final int itemQuantity = item.quantity ?? 0;
                          final double currentTotal = itemPrice * itemQuantity;
                          
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${item.productName ?? 'Sản phẩm không tên'} (x$itemQuantity) - ${currentTotal.toStringAsFixed(0)} ₫',
                              style: const TextStyle(fontSize: 14),
                            ),
                          );
                        }),

                        const SizedBox(height: 16),

                        // Thanh cuộn ngang chứa danh sách các nút cập nhật trạng thái nhanh
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: OrderStatus.values.map((status) {
                              final isCurrent = order.status == status;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: OutlinedButton(
                                  onPressed: isCurrent
                                      ? null
                                      : () async {
                                          final success = await provider.updateOrderStatus(order.id, status);
                                          if (success && mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Đã cập nhật thành ${status.displayName}'),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: status.color),
                                    foregroundColor: status.color, // Đồng bộ màu chữ theo màu viền trạng thái
                                  ),
                                  child: Text(status.displayName),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}