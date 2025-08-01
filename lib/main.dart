import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/cart_screen.dart';
import 'data/provider/cart_provider.dart';
import '../widgets/user_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HUFLIT Shoes',
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/cart': (context) => const CartScreen(),
      },
      theme: ThemeData(
        scaffoldBackgroundColor:
            Colors.white, // Đảm bảo toàn bộ ứng dụng có nền trắng
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white, // AppBar cũng có nền trắng
          elevation: 0,
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor:
              Colors.white, // Đảm bảo màu nền của BottomNavigationBar là trắng
          selectedItemColor: Colors.black, // Màu item được chọn
          unselectedItemColor: Colors.grey, // Màu item chưa được chọn
        ),
      ),
    );
  }
}
