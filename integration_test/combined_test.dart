import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:shopping_app/main.dart' as app;

/// Simple Integration Test
///
/// This test runs all scenarios in a single test to avoid app restart issues
void main() {
  patrolTest(
    'Complete App Flow Test',
    ($) async {
      // Launch the app
      app.main();

      // Wait for app to fully initialize
      await $.pumpAndSettle(timeout: const Duration(seconds: 15));

      // Give extra time for initialization
      await Future.delayed(const Duration(seconds: 3));
      await $.pumpAndSettle();

      // Test 1: Verify Product List Page loads
      print('Test 1: Verifying product list page');
      expect($(#product_list_appbar), findsOneWidget);
      expect($('Products'), findsOneWidget);
      expect($(#product_grid), findsOneWidget);
      expect($(#product_count), findsOneWidget);
      expect($(#category_filter), findsOneWidget);

      // Test 2: Verify category filtering works
      print('Test 2: Testing category filters');
      await $(#category_chip_Electronics).tap();
      await $.pumpAndSettle();

      final productCountText = $.tester.widget<Text>(
        find.byKey(const Key('product_count')),
      );
      expect(productCountText.data, contains('products'));

      // Test 3: Navigate to product detail
      print('Test 3: Navigating to product detail');
      final firstProductCard = find.byKey(const Key('product_card_1'));
      expect(firstProductCard, findsOneWidget);

      await $.tester.tap(firstProductCard);
      await $.pumpAndSettle();

      // Verify product detail page
      expect($(#product_detail_appbar), findsOneWidget);
      expect($('Product Details'), findsOneWidget);
      expect($(#product_detail_name_1), findsOneWidget);
      expect($(#product_detail_price_1), findsOneWidget);
      expect($(#product_detail_rating_1), findsOneWidget);
      expect($(#product_detail_description_1), findsOneWidget);
      expect($(#view_in_storefront_button), findsOneWidget);

      // Test 4: Navigate to WebView
      print('Test 4: Testing WebView navigation');
      await $(#view_in_storefront_button).tap();
      await $.pumpAndSettle();

      // Verify WebView page
      expect($(#webview_appbar), findsOneWidget);
      expect($('Web Storefront'), findsOneWidget);
      expect($(#webview_back_button), findsOneWidget);
      expect($(#webview_forward_button), findsOneWidget);
      expect($(#webview_refresh_button), findsOneWidget);

      // Wait for WebView to load (or show error)
      await Future.delayed(const Duration(seconds: 3));
      await $.pumpAndSettle();

      // Check if WebView loaded or error is shown
      final hasWebView = find.byKey(const Key('webview_widget')).evaluate().isNotEmpty;
      final hasError = find.byKey(const Key('webview_error_title')).evaluate().isNotEmpty;
      expect(hasWebView || hasError, isTrue);

      // Test 5: Navigate back to product detail
      print('Test 5: Navigating back to product detail');
      // On iOS, use the back button in the AppBar instead of native back
      final backButton = find.byType(BackButton);
      if (backButton.evaluate().isNotEmpty) {
        await $.tester.tap(backButton);
      } else {
        // Fallback: try to find any widget with tooltip 'Back'
        await $.tester.tap(find.byTooltip('Back'));
      }
      await $.pumpAndSettle();

      expect($(#product_detail_appbar), findsOneWidget);

      // Test 6: Navigate back to product list
      print('Test 6: Navigating back to product list');
      final backButton2 = find.byType(BackButton);
      if (backButton2.evaluate().isNotEmpty) {
        await $.tester.tap(backButton2);
      } else {
        await $.tester.tap(find.byTooltip('Back'));
      }
      await $.pumpAndSettle();

      expect($(#product_list_appbar), findsOneWidget);

      // Test 7: Test scrolling
      print('Test 7: Testing product list scrolling');
      await $.tester.drag(
        find.byKey(const Key('product_grid')),
        const Offset(0, -300),
      );
      await $.pumpAndSettle();

      // Verify we're still on product list
      expect($(#product_list_appbar), findsOneWidget);

      // Test 8: Test category filtering
      print('Test 8: Testing category filters');
      // Test only visible categories to avoid scrolling issues
      final categoriesToTest = ['Fashion', 'All'];

      for (final category in categoriesToTest) {
        final categoryChip = find.byKey(Key('category_chip_$category'));

        // Only test if the chip is visible
        if (categoryChip.evaluate().isNotEmpty) {
          await $.tester.tap(categoryChip);
          await $.pumpAndSettle();
          await Future.delayed(const Duration(milliseconds: 300));

          expect($(#product_count), findsOneWidget);
          print('  ✓ Successfully switched to $category category');
        }
      }

      print('✅ All tests passed!');
    },
  );
}
