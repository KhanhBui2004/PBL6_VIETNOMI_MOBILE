import 'package:flutter/material.dart';
import '../../../core/widgets/app_navbar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppNavbar(title: "Trang chủ"),
      body: const Center(
        child: Text(
          "Chào mừng bạn đã đăng nhập thành công!",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
