import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';
import '../../core/utils/responsive_util.dart';
import '../../core/utils/validation_util.dart';
import '../../core/di/dependency_injection.dart';
import '../controllers/auth_controller.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'home_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authController = getIt<AuthController>();
  final ImagePicker _imagePicker = ImagePicker();
  bool _obscurePassword = true;
  File? _profileImage;
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (pickedFile != null) {
        // Save image to app directory
        final appDir = await getApplicationDocumentsDirectory();
        final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedImage = await File(pickedFile.path).copy(
          '${appDir.path}/$fileName',
        );
        setState(() {
          _profileImage = savedImage;
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
  Future<void> _handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      final success = await _authController.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        profileImagePath: _profileImage?.path,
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
      backgroundColor: AppColors.primary, // Gradient ka base color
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
            // --- Top Section: Title & Back Button ---
            SizedBox(height: res.hp(6)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: res.wp(4)),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: res.sp(22),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // --- Profile Image Picker (Floating) ---
            SizedBox(height: res.hp(2)),
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
                    ),
                    child: CircleAvatar(
                      radius: res.wp(14),
                      backgroundColor: Colors.white.withOpacity(0.2),
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null
                          ? Icon(Icons.person, size: res.wp(14), color: Colors.white)
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.camera_alt, size: res.wp(4), color: AppColors.accent),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: res.hp(4)),

            // --- Bottom Section: White Form Container ---
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: res.wp(7)),
                decoration: const BoxDecoration(
                  color: AppColors.background,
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
                        SizedBox(height: res.hp(5)),

                        // Name Field
                        CustomTextField(
                          controller: _nameController,
                          hintText: AppConstants.nameHint,
                          labelText: AppConstants.nameLabel,
                          prefixIcon: Icons.person_outline,
                          validator: ValidationUtil.validateName,
                        ),
                        SizedBox(height: res.hp(2)),

                        // Email Field
                        CustomTextField(
                          controller: _emailController,
                          hintText: AppConstants.emailHint,
                          labelText: AppConstants.emailLabel,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: ValidationUtil.validateEmail,
                        ),
                        SizedBox(height: res.hp(2)),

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

                        // Sign Up Button
                        Obx(() => SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            text: AppConstants.signupButton,
                            onPressed: _handleSignUp,
                            isLoading: _authController.isLoading.value,
                          ),
                        )),

                        SizedBox(height: res.hp(3)),

                        // Login Navigation
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: TextStyle(
                                fontSize: res.sp(14),
                                color: AppColors.textSecondary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Get.back(),
                              child: Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: res.sp(14),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: res.hp(5)),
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