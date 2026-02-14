
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/responsive_util.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final double? borderRadius;

  const CustomButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.borderRadius,
  }) : super(key: key);

  @override
  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Container(
      width: width ?? responsive.wp(90),
      height: height ?? responsive.hp(6.5),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(
          borderRadius ?? responsive.wp(3),
        ),
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              borderRadius ?? responsive.wp(3),
            ),
          ),
        ),
        child: isLoading
            ? SizedBox(
          width: responsive.wp(6),
          height: responsive.wp(6),
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.textWhite,
            ),
          ),
        )
            : Text(
          text,
          style: TextStyle(
            color: textColor ?? AppColors.textWhite,
            fontSize: responsive.sp(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

}