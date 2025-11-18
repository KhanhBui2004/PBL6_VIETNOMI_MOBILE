import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../utils/helper.dart';
import '../../routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late Timer _timer;

  @override
  void initState() {
    // _timer = Timer(Duration(milliseconds: 4000), () {
    //   Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    // });
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Đợi 2–3 giây cho hiệu ứng splash
    await Future.delayed(const Duration(seconds: 3));

    // Kiểm tra token trong secure storage
    final token = await _secureStorage.read(key: 'accessToken');

    debugPrint("token $token");

    if (!mounted) return; // tránh lỗi nếu widget bị dispose sớm

    if (token != null && token.isNotEmpty) {
      // 👉 Người dùng đã đăng nhập => chuyển sang trang Home
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      // 👉 Chưa đăng nhập => chuyển sang trang Login
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: Helper.getScreenWidth(context),
        height: Helper.getScreenHeight(context),
        child: Stack(
          children: [
            Container(
              height: double.infinity,
              width: double.infinity,
              child: Image.asset(
                Helper.getAssetName("splashIcon.png", "virtual"),
                fit: BoxFit.fill,
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Image.asset(Helper.getAssetName("vnfoods.png", "virtual")),
            ),
          ],
        ),
      ),
    );
  }
}
