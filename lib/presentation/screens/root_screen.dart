// Is widget ko apna initial route banayein
import 'package:chat_app/presentation/screens/splash_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../controllers/auth_controller.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class RootScreen extends GetView<AuthController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Jab tak Firebase check kar raha hai, Splash dikhayein
      if (!controller.isReady.value) {
        return const SplashScreen();
      }

      // Check karein user login hai ya nahi
      return controller.isAuthenticated.value
          ? const HomeScreen()
          : const LoginScreen();
    });
  }
}