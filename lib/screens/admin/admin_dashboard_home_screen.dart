import 'dart:ui';
import 'package:doan_lttdd/screens/admin/product/product_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/admin_auth_provide.dart';
import 'package:doan_lttdd/provider/user_admin_provider.dart';
import 'package:doan_lttdd/provider/product_admin_provider.dart';
import 'package:doan_lttdd/screens/admin/user/user_list_screen.dart';
import 'package:doan_lttdd/screens/admin/order/order_list_screen.dart';
import 'package:doan_lttdd/screens/admin/analytics/analytics_screen.dart';
import 'package:doan_lttdd/models/order_model.dart';
import 'package:doan_lttdd/provider/order_provider.dart';
import 'package:doan_lttdd/provider/auth_provider.dart';
import 'package:doan_lttdd/models/order_model.dart';   // cho OrderStatus
import 'package:doan_lttdd/provider/order_provider.dart';
import 'package:doan_lttdd/provider/chat_provider.dart';
import 'package:doan_lttdd/models/message_model.dart';
import 'package:doan_lttdd/screens/admin/admin_chat_screen.dart';
class AdminDashboardHomeScreen extends StatefulWidget {
  const AdminDashboardHomeScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardHomeScreen> createState() => _AdminDashboardHomeScreenState();
}

class _AdminDashboardHomeScreenState extends State<AdminDashboardHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final adminAuth = context.read<AdminAuthProvider>();
    final orderProvider = context.watch<OrderProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C1B),
      // Tông màu nền tối sâu thẳm giống hệt User
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) =>
              const LinearGradient(
                colors: [
                  Color(0xFFD946EF),
                  Color(0xFF8B5CF6)
                ], // Hồng và Tím Cyberpunk rực rỡ
              ).createShader(bounds),
          child: const Text(
            'Easy Control Panel',
            style: TextStyle(fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1),
          ),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFF16122C).withOpacity(0.4),
        // AppBar kính mờ
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD946EF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFFD946EF).withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: Colors.greenAccent),
                  const SizedBox(width: 6),
                  Text(
                    'Admin: ${adminAuth.adminName}',
                    style: const TextStyle(color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Theme(
            data: Theme.of(context).copyWith(
              cardColor: const Color(0xFF1E1A3A), // Màu nền Menu PopUp đồng bộ
            ),
            child: PopupMenuButton<int>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              itemBuilder: (BuildContext context) =>
              <PopupMenuEntry<int>>[
                PopupMenuItem<int>(
                  value: 0,
                  child: Row(
                    children: const [
                      Icon(Icons.person_outline_rounded, color: Colors.white70,
                          size: 18),
                      SizedBox(width: 8),
                      Text('Profile', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile - Coming Soon')),
                    );
                  },
                ),
                PopupMenuItem<int>(
                  value: 1,
                  child: Row(
                    children: const [
                      Icon(Icons.settings_outlined, color: Colors.white70,
                          size: 18),
                      SizedBox(width: 8),
                      Text('Settings', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings - Coming Soon')),
                    );
                  },
                ),
                const PopupMenuDivider(height: 1),
                PopupMenuItem<int>(
                  value: 2,
                  child: Row(
                    children: const [
                      Icon(Icons.logout_rounded, color: Colors.redAccent,
                          size: 18),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(color: Colors.redAccent)),
                    ],
                  ),
                  onTap: () => _handleLogout(context, adminAuth),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Quầng sáng Neon nền giống phía User tạo hiệu ứng sâu cho giao diện Admin
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF8B5CF6).withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD946EF).withOpacity(0.05),
              ),
            ),
          ),
          Row(
            children: [
              // --- SIDEBAR MENU KÍNH MỜ (GLASSMORPHISM) ---
              Container(
                width: 260,
                decoration: BoxDecoration(
                  color: const Color(0xFF120E25).withOpacity(0.6),
                  border: Border(
                    right: BorderSide(
                        color: Colors.white.withOpacity(0.05), width: 1),
                  ),
                ),
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Column(
                      children: [
                        // Header Sidebar Avatar Admin lung linh màu Neon
                        Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                  color: Colors.white.withOpacity(0.05)),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFD946EF),
                                      Color(0xFF8B5CF6)
                                    ],
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 32,
                                  backgroundColor: const Color(0xFF1A1632),
                                  child: const Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 36,
                                    color: Color(0xFFD946EF),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                adminAuth.adminName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                adminAuth.adminUser?.email ??
                                    'admin@cybershop.com',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Danh sách tính năng chính điều hướng (Kén nền chuyển động nhẹ)
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(
                                vertical: 16, horizontal: 12),
                            children: [
                              _buildNavItem(
                                index: 0,
                                icon: Icons.dashboard_rounded,
                                label: 'Dashboard Overview',
                                onTap: () => setState(() => _selectedIndex = 0),
                              ),
                              const SizedBox(height: 8),
                              _buildNavItem(
                                index: 1,
                                icon: Icons.people_alt_rounded,
                                label: 'User Management',
                                onTap: () => setState(() => _selectedIndex = 1),
                              ),
                              const SizedBox(height: 8),
                              _buildNavItem(
                                index: 2,
                                icon: Icons.shopping_basket_rounded,
                                label: 'Product Management',
                                onTap: () => setState(() => _selectedIndex = 2),
                              ),
                              const SizedBox(height: 8),
                              _buildNavItem(
                                index: 3,
                                icon: Icons.receipt_long_rounded,
                                label: 'Order Management',
                                onTap: () => setState(() => _selectedIndex = 3),
                              ),
                              const SizedBox(height: 8),
                              _buildNavItem(
                                index: 4,
                                icon: Icons.analytics_rounded,
                                label: 'Data Analytics',
                                onTap: () => setState(() => _selectedIndex = 4),
                              ),
                              const SizedBox(height: 8),
                              _buildNavItem(
                                index: 5,
                                icon: Icons.analytics_rounded,
                                label: 'chat',
                                onTap: () => setState(() => _selectedIndex = 5),
                              ),
                            ],
                          ),
                        ),
                        // Nút Logout viền đỏ cảnh báo neon cực ngầu ở đáy Sidebar
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(
                                color: Colors.white.withOpacity(0.05))),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _handleLogout(context, adminAuth),
                              icon: const Icon(Icons.logout_rounded, size: 18,
                                  color: Colors.white),
                              label: const Text(
                                'SYSTEM LOGOUT',
                                style: TextStyle(fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                    fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444)
                                    .withOpacity(0.15),
                                side: const BorderSide(
                                    color: Color(0xFFEF4444), width: 1.2),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // --- VÙNG HIỂN THỊ NỘI DUNG CHÍNH ---
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isSelected = _selectedIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: isSelected
            ? LinearGradient(
          colors: [
            const Color(0xFFD946EF).withOpacity(0.2),
            const Color(0xFF8B5CF6).withOpacity(0.05),
          ],
        )
            : null,
        border: isSelected ? Border.all(
            color: const Color(0xFFD946EF).withOpacity(0.4)) : null,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFFD946EF) : Colors.white54,
          size: 20,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white60,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
            letterSpacing: 0.3,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return _buildUserManagementContent();
      case 2:
        return _buildProductManagementContent();
      case 3:
        return _buildOrderManagementContent();
      case 4:
        return _buildAnalyticsContent();
      case 5:
        return _buildSupportChatContent();

      default:
        return _buildDashboardContent();
    }
  }


  Widget _buildSupportChatContent() {
    return const AdminChatScreen();
  }

  void _handleLogout(BuildContext context, AdminAuthProvider adminAuth) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  adminAuth.logout();
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, '/login');
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Logout'),
              ),
            ],
          ),
    );
  }
}


  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Core Monitor',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            'Real-time control status and application diagnostics.',
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.4)),
          ),
          const SizedBox(height: 32),
          // Bố cục lưới thẻ Thống kê rực màu Neon
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [


            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserManagementContent() => const UsersListScreen();
  Widget _buildProductManagementContent() => const ProductsListScreen();
  Widget _buildOrderManagementContent() => const OrdersListScreen();
  Widget _buildAnalyticsContent() => const AnalyticsScreen();



  // Thẻ thống kê kính mờ với viền sáng mỏng theo từng tông màu riêng biệt
  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16122C).withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context, AdminAuthProvider adminAuth) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E1A3A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.white.withOpacity(0.1))),
          title: const Text('System Disconnect', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: const Text('Are you sure you want to log out of the admin panel?', style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                adminAuth.logout();
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
