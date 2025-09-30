import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/auth/auth_service.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _navigateUser();
  }

  _navigateUser() async {
    await Future.delayed(const Duration(seconds: 2)); // splash delay
    if (_authService.isLogin()) {
      Get.offAllNamed("/dashboard"); // ✅ user already logged in
    } else {
      Get.offAllNamed("/login"); // ✅ go to login
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset("assets/images/splash_logo.png",
            width: 250, height: 250),
      ),
    );
  }
}
