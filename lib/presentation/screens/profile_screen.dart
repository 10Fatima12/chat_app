import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/di/dependency_injection.dart';
import '../../core/utils/responsive_util.dart';
import '../controllers/auth_controller.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    // Responsive instance
    final res = context.responsive;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true, // Header design behtar dikhane ke liye
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Obx(() {
        final user = authController.currentUser.value;

        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final String? imagePath = user.profileImagePath;
        final bool hasValidImage = imagePath != null &&
            imagePath.isNotEmpty &&
            File(imagePath).existsSync();

        return SingleChildScrollView(
          child: Column(
            children: [
              // --- Responsive Header with Overlapping Circle ---
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Blue Gradient Header
                  Container(
                    height: res.hp(30), // Screen ka 25% height
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(50),
                        bottomRight: Radius.circular(50),
                      ),
                    ),
                  ),

                  // Overlapping Profile Image
                  Positioned(
                    top: res.hp(21),
                    child: Container(
                      padding: EdgeInsets.all(res.wp(1)),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
                        ],
                      ),
                      child: CircleAvatar(
                        radius: res.wp(15), // Responsive Radius
                        backgroundColor: AppColors.background,
                        backgroundImage: hasValidImage
                            ? FileImage(File(imagePath))
                            : null,
                        child: !hasValidImage
                            ? Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                          style: TextStyle(
                              fontSize: res.sp(40),
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary
                          ),
                        )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),

              // Spacing for the overlapping image
              SizedBox(height: res.hp(10)),

              // --- Responsive Fields Section ---
              Padding(
                padding: EdgeInsets.symmetric(horizontal: res.wp(6)),
                child: Column(
                  children: [
                    _buildGlassField(
                      res: res,
                      label: "Full Name",
                      value: user.name,
                      icon: Icons.person_outline,
                    ),
                    SizedBox(height: res.hp(2)),
                    _buildGlassField(
                      res: res,
                      label: "Email Address",
                      value: user.email,
                      icon: Icons.email_outlined,
                    ),
                    SizedBox(height: res.hp(2)),
                    _buildGlassField(
                      res: res,
                      label: "Account Status",
                      value: "Verified User",
                      icon: Icons.verified_user_outlined,
                      isStatus: true,
                    ),
                  ],
                ),
              ),

              SizedBox(height: res.hp(5)),

              // --- Responsive Logout Button ---
              Padding(
                padding: EdgeInsets.symmetric(horizontal: res.wp(6)),
                child: _buildLogoutButton(authController, res),
              ),
              SizedBox(height: res.hp(4)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGlassField({
    required ResponsiveUtil res,
    required String label,
    required String value,
    required IconData icon,
    bool isStatus = false,
  }) {
    return Container(
      padding: EdgeInsets.all(res.wp(4)),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(res.wp(2.5)),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.accent, size: res.sp(22)),
          ),
          SizedBox(width: res.wp(4)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: res.sp(12))),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: res.sp(16),
                    fontWeight: FontWeight.w600,
                    color: isStatus ? AppColors.success : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(AuthController authController, ResponsiveUtil res) {
    return InkWell(
      onTap: () async {
        await authController.logout();
        Get.offAll(() => const LoginScreen());
      },
      child: Container(
        height: res.hp(7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.white, size: res.sp(20)),
            SizedBox(width: res.wp(2)),
            Text("Logout Account",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: res.sp(16))
            ),
          ],
        ),
      ),
    );
  }
}