import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config/env.dart';
import 'features/products/product_list_page.dart';
import 'utils/constants.dart';

/// Main entry point for the Flutter application
///
/// This app demonstrates integration between:
/// - Native Flutter UI (Product List & Detail screens)
/// - WebView content (Web-based storefront)
/// - Environment configuration (.env)
/// - Patrol integration testing
///
/// The app follows a clean architecture pattern with:
/// - config/ for environment setup
/// - features/ for feature modules
/// - models/ for data models
/// - data/ for sample data
void main() async {
  // Ensure Flutter binding is initialized before async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Note: GoogleFonts will fetch fonts from cache/network as needed
  // We don't set allowRuntimeFetching = false to avoid requiring bundled fonts

  // Load environment variables from .env file
  // This must complete before the app runs to ensure
  // configuration like WEB_BASE_URL is available
  try {
    await Env.init().timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        debugPrint('⚠️ Env init timed out, using defaults');
      },
    );
  } catch (e) {
    debugPrint('❌ Failed to initialize environment: $e');
    debugPrint('⚠️  Make sure .env file exists with WEB_BASE_URL');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          background: AppColors.background,
          error: AppColors.error,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        scaffoldBackgroundColor: AppColors.background,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
          ),
          color: AppColors.surface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.onPrimary,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 2,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
            ),
            textStyle: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 2,
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surface,
          selectedColor: AppColors.primary,
          labelStyle: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppBorderRadius.sm),
          ),
        ),
      ),
      // Start the app with the Product List page
      home: const ProductListPage(),
    );
  }
}
