import 'package:flutter/material.dart';

/// Consistent spacing values throughout the app
class AppSpacing {
  AppSpacing._();

  // Base spacing unit (8dp system)
  static const double unit = 8.0;
  
  // Spacing values
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
  
  // Screen padding
  static const double screenPadding = 20.0;
  static const double screenPaddingSmall = 16.0;
  
  // Border radius
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 24.0;
  static const double radiusXxl = 32.0;
  static const double radiusFull = 999.0;
  
  // Card specific
  static const double cardRadius = 16.0;
  static const double cardPadding = 16.0;
  static const double cardElevation = 2.0;
  
  // Button sizes
  static const double buttonHeight = 56.0;
  static const double buttonHeightSmall = 44.0;
  static const double buttonRadius = 12.0;
  
  // Icon sizes
  static const double iconXs = 16.0;
  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;
  
  // Touch targets (minimum 48dp for accessibility)
  static const double touchTarget = 48.0;
  
  // Bottom navigation
  static const double bottomNavHeight = 80.0;
  
  // App bar
  static const double appBarHeight = 64.0;
  
  // FAB
  static const double fabSize = 56.0;
  static const double fabSizeLarge = 72.0;
  
  // Common EdgeInsets
  static const EdgeInsets paddingAll = EdgeInsets.all(md);
  static const EdgeInsets paddingHorizontal = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets paddingVertical = EdgeInsets.symmetric(vertical: md);
  static const EdgeInsets paddingScreen = EdgeInsets.symmetric(horizontal: screenPadding);
  static const EdgeInsets paddingCard = EdgeInsets.all(cardPadding);
  
  // Vertical gaps
  static const SizedBox verticalGapXxs = SizedBox(height: xxs);
  static const SizedBox verticalGapXs = SizedBox(height: xs);
  static const SizedBox verticalGapSm = SizedBox(height: sm);
  static const SizedBox verticalGapMd = SizedBox(height: md);
  static const SizedBox verticalGapLg = SizedBox(height: lg);
  static const SizedBox verticalGapXl = SizedBox(height: xl);
  static const SizedBox verticalGapXxl = SizedBox(height: xxl);
  
  // Horizontal gaps
  static const SizedBox horizontalGapXxs = SizedBox(width: xxs);
  static const SizedBox horizontalGapXs = SizedBox(width: xs);
  static const SizedBox horizontalGapSm = SizedBox(width: sm);
  static const SizedBox horizontalGapMd = SizedBox(width: md);
  static const SizedBox horizontalGapLg = SizedBox(width: lg);
  static const SizedBox horizontalGapXl = SizedBox(width: xl);
}

