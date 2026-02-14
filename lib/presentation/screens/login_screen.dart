import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/utils/validation_util.dart';
import '../../core/di/dependency_injection.dart';
import '../controllers/auth_controller.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'signup_screen.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ... (Sari properties aur methods wahi hain) ...
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authController = getIt<AuthController>();
  bool _obscurePassword = true;
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final success = await _authController.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (success) {
        Get.off(() => const HomeScreen());
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final res = context.responsive;

    return Scaffold(
      backgroundColor: AppColors.primary, // Base background color
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // --- Top Section: Icon & Welcome ---
            SizedBox(height: res.hp(10)),
            Image.asset(
              'assets/images/login.png',
              width: res.wp(25),
              height: res.wp(25),
            ),

            SizedBox(height: res.hp(2)),
            Text(
              'Welcome Back',
              style: TextStyle(
                fontSize: res.sp(28),
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
            Text(
              'Login to continue your chats',
              style: TextStyle(
                fontSize: res.sp(15),
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            SizedBox(height: res.hp(5)),

            // --- Bottom Section: Interactive White Card ---
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: res.wp(7)),
                decoration: const BoxDecoration(
                  color: AppColors.background, // F5F6FA
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        SizedBox(height: res.hp(6)),

                        // Email Field
                        CustomTextField(
                          controller: _emailController,
                          hintText: AppConstants.emailHint,
                          labelText: AppConstants.emailLabel,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: ValidationUtil.validateEmail,
                        ),
                        SizedBox(height: res.hp(2.5)),

                        // Password Field
                        CustomTextField(
                          controller: _passwordController,
                          hintText: AppConstants.passwordHint,
                          labelText: AppConstants.passwordLabel,
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscurePassword,
                          validator: ValidationUtil.validatePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.iconSecondary,
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),

                        SizedBox(height: res.hp(5)),

                        // Login Button (Wrapped in Obx for Loading logic)
                        Obx(() => SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            text: AppConstants.loginButton,
                            onPressed: _handleLogin,
                            isLoading: _authController.isLoading.value,
                          ),
                        )),

                        SizedBox(height: res.hp(4)),

                        // Sign Up Navigation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                fontSize: res.sp(14),
                                color: AppColors.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Get.to(() => const SignUpScreen()),
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: res.sp(14),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: res.hp(4)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
