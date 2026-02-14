import 'package:flutter/material.dart';

class ResponsiveUtil {
  final BuildContext context;

  ResponsiveUtil(this.context);

  // Screen dimensions
  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;

  // Safe area padding
  EdgeInsets get padding => MediaQuery.of(context).padding;
  double get topPadding => MediaQuery.of(context).padding.top;
  double get bottomPadding => MediaQuery.of(context).padding.bottom;

  // Responsive width
  double wp(double percentage) => screenWidth * percentage / 100;

  // Responsive height
  double hp(double percentage) => screenHeight * percentage / 100;

  //Responsive font size
  double sp(double size) {
    final scaleFactor = screenWidth / 375; // Base width (iPhone 11 Pro)
    return size * scaleFactor;
  }

  // Device type checks
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;

  // Orientation
  bool get isPortrait => MediaQuery.of(context).orientation == Orientation.portrait;
  bool get isLandscape => MediaQuery.of(context).orientation == Orientation.landscape;

  // Keyboard visibility
  bool get isKeyboardOpen => MediaQuery.of(context).viewInsets.bottom > 0;

  // Text scale factor
  double get textScaleFactor => MediaQuery.of(context).textScaleFactor;

  // Adaptive spacing
  double get spacing4 => wp(1);
  double get spacing8 => wp(2);
  double get spacing12 => wp(3);
  double get spacing16 => wp(4);
  double get spacing20 => wp(5);
  double get spacing24 => wp(6);
  double get spacing32 => wp(8);

  // Adaptive padding
  EdgeInsets get paddingAll16 => EdgeInsets.all(wp(4));
  EdgeInsets get paddingAll20 => EdgeInsets.all(wp(5));
  EdgeInsets get paddingHorizontal16 => EdgeInsets.symmetric(horizontal: wp(4));
  EdgeInsets get paddingVertical16 => EdgeInsets.symmetric(vertical: hp(2));
}

// Extension for easy access
extension ResponsiveContext on BuildContext {
  ResponsiveUtil get responsive => ResponsiveUtil(this);
}
