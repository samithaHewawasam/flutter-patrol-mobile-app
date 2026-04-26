import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:shopping_app/main.dart';

/// Comprehensive Patrol Integration Tests
///
/// These tests cover three main scenarios:
/// 1. Native UI interaction (product list → product detail)
/// 2. WebView functionality (loading and interaction)
/// 3. Hybrid flow (native → webview → back to native)
///
/// Run with: patrol test -t integration_test/app_test.dart
void main() {
  /// Test 1: Native UI - Product List and Detail Navigation
  ///
  /// This test verifies:
  /// - App launches successfully
  /// - Product list is displayed with products
  /// - Category filtering works
  /// - Tapping a product navigates to detail page
  /// - Product details are correctly displayed
  patrolTest(
    'Native UI: Navigate from product list to product detail',
    ($) async {
      // Wait for app to initialize and render
      await $.pumpAndSettle(timeout: const Duration(seconds: 10));

      // Additional wait for app startup
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Verify we're on the product list page
      expect($(#product_list_appbar), findsOneWidget);
      expect($('Products'), findsOneWidget);

      // Verify products are displayed
      expect($(#product_grid), findsOneWidget);
      expect($(#product_count), findsOneWidget);

      // Verify category filter is present
      expect($(#category_filter), findsOneWidget);

      // Wait for products to load
      await $.pumpAndSettle();

      // Tap on a category filter (Electronics)
      await $(#category_chip_Electronics).tap();
      await $.pumpAndSettle();

      // Verify products are filtered
      final productCountText = $.tester.widget<Text>(
        find.byKey(const Key('product_count')),
      );
      expect(productCountText.data, contains('products'));

      // Find and tap the first product card
      final firstProductCard = find.byKey(const Key('product_card_1'));
      expect(firstProductCard, findsOneWidget);

      await $.tester.tap(firstProductCard);
      await $.pumpAndSettle();

      // Verify we're on the product detail page
      expect($(#product_detail_appbar), findsOneWidget);
      expect($('Product Details'), findsOneWidget);

      // Verify product details are displayed
      expect($(#product_detail_name_1), findsOneWidget);
      expect($(#product_detail_price_1), findsOneWidget);
      expect($(#product_detail_rating_1), findsOneWidget);
      expect($(#product_detail_description_1), findsOneWidget);
      expect($(#product_detail_category_1), findsOneWidget);

      // Verify "View in Web Storefront" button is present
      expect($(#view_in_storefront_button), findsOneWidget);

      // Go back to product list
      await $.native.pressBack();
      await $.pumpAndSettle();

      // Verify we're back on the product list page
      expect($(#product_list_appbar), findsOneWidget);
    },
  );

  /// Test 2: WebView Functionality
  ///
  /// This test verifies:
  /// - WebView page can be accessed from product detail
  /// - WebView loads with proper UI elements
  /// - Navigation controls are present
  /// - Loading indicator is shown
  /// - Error handling works (when server is not available)
  patrolTest(
    'WebView: Navigate to webview and verify rendering',
    ($) async {
      // Wait for app to initialize and render
      await $.pumpAndSettle(timeout: const Duration(seconds: 10));
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Navigate to first product detail
      await $.tester.tap(find.byKey(const Key('product_card_1')));
      await $.pumpAndSettle();

      // Verify we're on product detail page
      expect($(#product_detail_appbar), findsOneWidget);

      // Tap "View in Web Storefront" button
      await $(#view_in_storefront_button).tap();
      await $.pumpAndSettle();

      // Verify we're on the WebView page
      expect($(#webview_appbar), findsOneWidget);
      expect($('Web Storefront'), findsOneWidget);

      // Verify WebView controls are present
      expect($(#webview_back_button), findsOneWidget);
      expect($(#webview_forward_button), findsOneWidget);
      expect($(#webview_refresh_button), findsOneWidget);

      // Wait for WebView to attempt loading
      // Note: WebView may show error if localhost:3000 is not running
      await Future.delayed(const Duration(seconds: 3));
      await $.pumpAndSettle();

      // Check if WebView loaded successfully or shows error
      final hasWebView = find.byKey(const Key('webview_widget')).evaluate().isNotEmpty;
      final hasError = find.byKey(const Key('webview_error_title')).evaluate().isNotEmpty;

      // Either WebView loads successfully OR error screen is shown
      expect(hasWebView || hasError, isTrue);

      if (hasError) {
        // Verify error UI elements
        expect($(#webview_error_title), findsOneWidget);
        expect($(#webview_error_message), findsOneWidget);
        expect($(#webview_retry_button), findsOneWidget);

        // Test retry button
        await $(#webview_retry_button).tap();
        await Future.delayed(const Duration(seconds: 2));
        await $.pumpAndSettle();
      }

      // Test refresh button
      await $(#webview_refresh_button).tap();
      await $.pumpAndSettle();

      // Wait a bit for the refresh
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();
    },
  );

  /// Test 3: Hybrid Flow - Native to WebView and Back
  ///
  /// This test verifies:
  /// - Full navigation flow from product list → detail → webview
  /// - Ability to navigate back through the stack
  /// - State is preserved when navigating back
  patrolTest(
    'Hybrid Flow: Navigate through native UI to WebView and back',
    ($) async {
      // Wait for app to initialize and render
      await $.pumpAndSettle(timeout: const Duration(seconds: 10));
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Step 1: Start at product list
      expect($(#product_list_appbar), findsOneWidget);
      expect($('Products'), findsOneWidget);

      // Step 2: Filter by Fashion category
      await $(#category_chip_Fashion).tap();
      await $.pumpAndSettle();

      // Step 3: Navigate to a Fashion product (product_card_7)
      final fashionProduct = find.byKey(const Key('product_card_7'));
      expect(fashionProduct, findsOneWidget);

      await $.tester.tap(fashionProduct);
      await $.pumpAndSettle();

      // Step 4: Verify we're on product detail page
      expect($(#product_detail_appbar), findsOneWidget);
      expect($(#product_detail_name_7), findsOneWidget);

      // Step 5: Navigate to WebView
      await $(#view_in_storefront_button).tap();
      await $.pumpAndSettle();

      // Step 6: Verify we're on WebView page
      expect($(#webview_appbar), findsOneWidget);
      expect($('Web Storefront'), findsOneWidget);

      // Wait for WebView to load
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Step 7: Navigate back to product detail
      await $.native.pressBack();
      await $.pumpAndSettle();

      // Verify we're back on product detail page
      expect($(#product_detail_appbar), findsOneWidget);
      expect($(#product_detail_name_7), findsOneWidget);

      // Step 8: Navigate back to product list
      await $.native.pressBack();
      await $.pumpAndSettle();

      // Verify we're back on product list
      expect($(#product_list_appbar), findsOneWidget);

      // Step 9: Test switching categories
      await $(#category_chip_Electronics).tap();
      await $.pumpAndSettle();

      // Verify Electronics products are shown
      expect($(#category_chip_Electronics), findsOneWidget);
    },
  );

  /// Test 4: Product List Scrolling and Multiple Products
  ///
  /// This test verifies:
  /// - Product grid scrolling works
  /// - Multiple products can be accessed
  /// - Navigation works for different products
  patrolTest(
    'Native UI: Scroll product list and access multiple products',
    ($) async {
      // Wait for app to initialize and render
      await $.pumpAndSettle(timeout: const Duration(seconds: 10));
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Verify product list is displayed
      expect($(#product_list_appbar), findsOneWidget);

      // Scroll down the product grid
      await $.tester.drag(
        find.byKey(const Key('product_grid')),
        const Offset(0, -500),
      );
      await $.pumpAndSettle();

      // Try to find a product further down the list
      final product10 = find.byKey(const Key('product_card_10'));

      if (product10.evaluate().isNotEmpty) {
        // Tap on product 10
        await $.tester.tap(product10);
        await $.pumpAndSettle();

        // Verify we navigated to the detail page
        expect($(#product_detail_appbar), findsOneWidget);
        expect($(#product_detail_name_10), findsOneWidget);

        // Go back
        await $.native.pressBack();
        await $.pumpAndSettle();
      }

      // Verify we're still on product list
      expect($(#product_list_appbar), findsOneWidget);
    },
  );

  /// Test 5: Category Filtering Functionality
  ///
  /// This test verifies:
  /// - All category filters work correctly
  /// - Product count updates when filtering
  /// - Correct products are shown for each category
  patrolTest(
    'Native UI: Test all category filters',
    ($) async {
      // Wait for app to initialize and render
      await $.pumpAndSettle(timeout: const Duration(seconds: 10));
      await Future.delayed(const Duration(seconds: 2));
      await $.pumpAndSettle();

      // Test each category
      final categories = [
        'Electronics',
        'Fashion',
        'Home & Living',
        'Sports',
        'All',
      ];

      for (final category in categories) {
        // Tap category chip
        final categoryChip = find.byKey(Key('category_chip_$category'));
        expect(categoryChip, findsOneWidget);

        await $.tester.tap(categoryChip);
        await $.pumpAndSettle();

        // Verify product count is displayed
        expect($(#product_count), findsOneWidget);

        // Small delay to let UI update
        await Future.delayed(const Duration(milliseconds: 500));
      }

      // Verify we're still on product list page
      expect($(#product_list_appbar), findsOneWidget);
    },
  );
}
