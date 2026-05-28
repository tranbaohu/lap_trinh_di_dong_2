import 'package:doan_lttdd/provider/admin_auth_provide.dart';
import 'package:doan_lttdd/screens/home_screen.dart';
import 'package:doan_lttdd/screens/auth/login_screen.dart';
import 'package:doan_lttdd/screens/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:doan_lttdd/provider/auth_provider.dart';
import 'package:doan_lttdd/provider/cart_provider.dart';
import 'package:doan_lttdd/provider/wishlist_provider.dart';
import 'package:doan_lttdd/provider/product_provider.dart';
import 'package:doan_lttdd/provider/order_provider.dart';
import 'package:doan_lttdd/screens/splash_screen.dart';
import 'package:doan_lttdd/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;
import 'package:doan_lttdd/screens/admin/admin_dashboard_home_screen.dart';
import 'package:doan_lttdd/provider/user_admin_provider.dart';
import 'package:doan_lttdd/provider/product_admin_provider.dart';
import 'package:doan_lttdd/provider/order_admin_provider.dart';
import 'package:path/path.dart';

void main() async {
  // Đảm bảo các dịch vụ hệ thống của Flutter đã sẵn sàng
  WidgetsFlutterBinding.ensureInitialized();


  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }


  // Kiểm tra nếu đang chạy trên Web
  if (kIsWeb) {
    print("Ứng dụng đang chạy trên Web - Bỏ qua cấu hình SQLite FFI");
  } else {
    // Nếu chạy trên Desktop (Windows, Linux, macOS)
    if (defaultTargetPlatform == TargetPlatform.windows || 
        defaultTargetPlatform == TargetPlatform.linux || 
        defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    // Chỉ khởi tạo Database khi không phải là môi trường Web
    await DatabaseHelper.instance.initDatabase();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => AdminAuthProvider()),
        ChangeNotifierProvider(create: (_) => UserAdminProvider()),
        ChangeNotifierProvider(create: (_) => ProductAdminProvider()),
        ChangeNotifierProvider(create: (_) => OrderAdminProvider()), 
      ],
      child: MaterialApp(
        title: 'Premium Cyber Store',
        debugShowCheckedModeBanner: false,
        
        // CẤU HÌNH THEME ĐỒNG BỘ DARK THEME PREMIUM PURPLE-PINK
        themeMode: ThemeMode.dark, // Ép ứng dụng luôn hiển thị chế độ tối
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          
          // Nền tối Cyberpunk sâu thẳm pha ánh tím đêm
          scaffoldBackgroundColor: const Color(0xFF0F0C1B), 
          
          // Định nghĩa cặp màu Gradient chủ đạo của toàn hệ thống
          primaryColor: const Color(0xFFD946EF), // Neon Pink (Hồng)
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFD946EF),    // Pink
            secondary: Color(0xFF8B5CF6),  // Purple (Tím)
            surface: Color(0xFF1E1A33),    // Màu nền bổ trợ cho các card thường
          ),
          
          // Cấu hình nền cho các ô card kính mờ mặc định (Glassmorphism base)
          cardColor: Colors.white.withOpacity(0.06), 
          
          // Định dạng chữ chung toàn App mượt mà, sắc nét
          fontFamily: 'Poppins', 
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white70),
            bodyMedium: TextStyle(color: Colors.white60),
          ),
          
          // Thiết kế thanh AppBar dạng trong suốt sang trọng
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),
        ),
        
        home: const SplashScreen(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/cart': (context) => const CartScreen(),
          '/admin-dashboard': (context) => const AdminDashboardHomeScreen(),
        },
      ),
    );
  }
}