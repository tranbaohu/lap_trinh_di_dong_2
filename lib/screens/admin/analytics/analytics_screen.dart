import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/order_admin_provider.dart';
import 'package:doan_lttdd/provider/user_admin_provider.dart';
import 'package:doan_lttdd/models/order_model.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrderAdminProvider>().fetchAllOrders();
        context.read<UserAdminProvider>().fetchUsers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
       title: const Text(' Data Analytics'),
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
      body: Consumer2<OrderAdminProvider, UserAdminProvider>(
        builder: (context, orderProvider, userProvider, child) {
          if (orderProvider.isLoading || userProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = orderProvider.orders;

          // Tính toán số lượng tổng quan
          final totalOrders = orders.length;
          final totalUsers = userProvider.users.length;

          final deliveredOrders = orders.where((o) => o.status == OrderStatus.delivered).toList();
          final pendingOrders = orders.where((o) => o.status == OrderStatus.pending).length;

          // Xử lý Null Safety an toàn khi fold dữ liệu doanh thu
          final totalRevenue = deliveredOrders.fold<double>(0.0, (sum, o) => sum + (o.totalAmount ?? 0.0));
          final potentialRevenue = orders.fold<double>(0.0, (sum, o) => sum + (o.totalAmount ?? 0.0));

          final avgOrderValue = deliveredOrders.isNotEmpty ? totalRevenue / deliveredOrders.length : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tổng quan cửa hàng', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4, // Tăng tỷ lệ để thẻ có thêm không gian chiều dọc, tránh overflow
                  children: [
                    _buildStatCard(Icons.attach_money, 'Doanh thu thực tế', '${totalRevenue.toStringAsFixed(0)} ₫', Colors.green),
                    _buildStatCard(Icons.pending_actions, 'Doanh thu tiềm năng', '${potentialRevenue.toStringAsFixed(0)} ₫', Colors.orange),
                    _buildStatCard(Icons.receipt_long, 'Tổng đơn hàng', totalOrders.toString(), Colors.blue),
                    _buildStatCard(Icons.people, 'Người dùng', totalUsers.toString(), Colors.purple),
                  ],
                ),

                const SizedBox(height: 24),

                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Chi tiết', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _buildDetailRow('Đơn đang chờ', pendingOrders.toString(), Colors.orange),
                        _buildDetailRow('Đơn đã hoàn thành', deliveredOrders.length.toString(), Colors.green),
                        _buildDetailRow('Giá trị đơn trung bình', '${avgOrderValue.toStringAsFixed(0)} ₫', Colors.indigo),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12), // Giảm bớt padding để tối ưu không gian hiển thị text
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Đảm bảo các widget dãn đều mà không bị tràn
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 4),
            // Sử dụng FittedBox để tự động co chữ nhỏ lại nếu dãy số doanh thu quá dài (tránh vỡ giao diện)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value, 
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              title, 
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15)),
        ],
      ),
    );
  }
}