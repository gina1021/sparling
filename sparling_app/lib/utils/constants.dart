import 'package:flutter/material.dart';

class AppColors {
  // Primary colors from design reference
  static const Color primary = Color(0xFF4CAF50); // Light green
  static const Color primaryDark = Color(0xFF388E3C);
  static const Color secondary = Color(0xFF2C3E50); // Dark gray
  static const Color accent = Color(0xFFF39C12); // Orange
  
  // Background colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color backgroundSecondary = Color(0xFFF8F9FA);
  static const Color backgroundDark = Color(0xFF2C3E50);
  
  // Text colors
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFFFFFFF);
  
  // Status colors
  static const Color success = Color(0xFF27AE60);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color info = Color(0xFF3498DB);
  
  // UI colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);
  static const Color shadow = Color(0x1A000000);
}

class AppSizes {
  // Spacing
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  
  // Border radius
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  
  // Button heights
  static const double buttonHeight = 48.0;
  static const double buttonHeightSmall = 36.0;
  
  // Input heights
  static const double inputHeight = 48.0;
  
  // Card padding
  static const double cardPadding = 16.0;
  
  // Bottom navigation height
  static const double bottomNavHeight = 60.0;
}

class AppTextStyles {
  static const TextStyle headline1 = TextStyle(
    fontSize: 32.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline3 = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle headline4 = TextStyle(
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body1 = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle body2 = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
  
  static const TextStyle button = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textLight,
  );
}

class ValidationRules {
  // Username validation
  static const int usernameMinLength = 3;
  static const int usernameMaxLength = 80;
  
  // Password validation
  static const int passwordMinLength = 6;
  
  // Height validation
  static const double heightMin = 0.0;
  static const double heightMax = 300.0;
}

class AppConstants {
  // Weight classes
  static const List<String> weightClasses = [
    'strawweight',
    'flyweight',
    'bantamweight',
    'featherweight',
    'lightweight',
    'welterweight',
    'middleweight',
    'light_heavyweight',
    'heavyweight',
    'super_heavyweight',
  ];
  
  // Levels
  static const List<String> levels = [
    'beginner',
    'intermediate',
    'advanced',
    'expert',
  ];
  
  // Sex options
  static const List<String> sexOptions = [
    'male',
    'female',
    'other',
  ];
  
  // Duration units
  static const List<String> durationUnits = [
    'Hours',
    'Minutes',
    'Days',
  ];
  
  // App name
  static const String appName = 'BoxingBuddy';
  static const String appTagline = 'Connect with local boxing';
  
  // API base URL
  static const String apiBaseUrl = 'http://localhost:5001/api';
  
  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user';
  
  // Animation durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 2);
  
  // Pagination
  static const int postsPerPage = 20;
  static const int conversationsPerPage = 10;
}

class AppIcons {
  // Navigation icons
  static const String home = 'assets/icons/home.svg';
  static const String search = 'assets/icons/search.svg';
  static const String add = 'assets/icons/add.svg';
  static const String chat = 'assets/icons/chat.svg';
  static const String profile = 'assets/icons/profile.svg';
  
  // Feature icons
  static const String person = 'assets/icons/person.svg';
  static const String people = 'assets/icons/people.svg';
  static const String location = 'assets/icons/location.svg';
  static const String clock = 'assets/icons/clock.svg';
  static const String filter = 'assets/icons/filter.svg';
  static const String sort = 'assets/icons/sort.svg';
  
  // Social icons
  static const String facebook = 'assets/icons/facebook.svg';
  static const String google = 'assets/icons/google.svg';
}

class AppImages {
  // Placeholder images
  static const String placeholderAvatar = 'assets/images/placeholder_avatar.png';
  static const String placeholderPost = 'assets/images/placeholder_post.png';
  
  // Logo
  static const String logo = 'assets/images/logo.png';
  static const String logoSmall = 'assets/images/logo_small.png';
}
