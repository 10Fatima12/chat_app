import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/di/dependency_injection.dart';
import '../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final authController = getIt<AuthController>();

  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  // SplashScreen.dart update karein

  // SplashScreen.dart update karein
  Future<void> _navigateToNextScreen() async {
    ever(authController.isReady,
            (ready) {
      if (ready) {
        if (authController.isAuthenticated.value) {
          Get.offAll(() => const HomeScreen());
        }
        else { Get.offAll(() => const LoginScreen()); }
      } }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🔹 Full screen background image
          Image.asset(
            'assets/images/splash.jpeg',
            fit: BoxFit.cover,
          ),
        ]
      ),
    );
  }
}