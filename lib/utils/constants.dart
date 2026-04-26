import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6200EE);
  static const Color secondary = Color(0xFF03DAC6);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFE0E0E0);
  static const Color error = Color(0xFFB00020);
  static const Color warning = Color(0xFFFF9800);
  static const Color onPrimary = Colors.white;
  static const Color onSecondary = Colors.black;
  static const Color onBackground = Colors.black87;
  static const Color onSurface = Colors.black87;
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppBorderRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

class AppStrings {
  static const String appName = 'Shopping App';
  static const String home = 'Home';
  static const String products = 'Products';
  static const String account = 'Account';
  static const String search = 'Search products...';
  static const String featured = 'Featured Products';
  static const String categories = 'Categories';
  static const String allProducts = 'All Products';
  static const String noResults = 'No products found';
  static const String profile = 'Profile';
  static const String orders = 'My Orders';
  static const String wishlist = 'Wishlist';
  static const String settings = 'Settings';
  static const String help = 'Help & Support';
  static const String logout = 'Logout';
  static const String welcome = 'Welcome back!';
  static const String shopNow = 'Shop your favorite products';
}

class AppCategories {
  static const List<String> all = [
    'All',
    'Electronics',
    'Fashion',
    'Home & Living',
    'Sports',
  ];
}
