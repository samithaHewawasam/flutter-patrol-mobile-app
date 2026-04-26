import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import 'package:webview_flutter/webview_flutter.dart';
import '../../config/env.dart';
import '../../utils/constants.dart';

/// WebView Page
///
/// Loads a web-based storefront using the URL from environment configuration.
/// Features:
/// - JavaScript execution enabled
/// - Navigation controls (back/forward)
/// - Refresh functionality
/// - Loading indicator
/// - Error handling
///
/// The URL is loaded from the .env file via the Env class.
/// Includes test keys for Patrol integration testing.
class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _canGoBack = false;
  bool _canGoForward = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    try {
      final url = Env.webBaseUrl;

      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(AppColors.background)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            },
            onPageFinished: (String url) async {
              setState(() {
                _isLoading = false;
              });
              await _updateNavigationState();
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint('WebView error: ${error.description}');
              setState(() {
                _isLoading = false;
                _hasError = true;
                _errorMessage = error.description;
              });
            },
            onNavigationRequest: (NavigationRequest request) {
              debugPrint('Navigation to: ${request.url}');
              return NavigationDecision.navigate;
            },
          ),
        )
        ..loadRequest(Uri.parse(url));
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _updateNavigationState() async {
    final canGoBack = await _controller.canGoBack();
    final canGoForward = await _controller.canGoForward();
    setState(() {
      _canGoBack = canGoBack;
      _canGoForward = canGoForward;
    });
  }

  Future<void> _reload() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    await _controller.reload();
  }

  Future<void> _goBack() async {
    if (_canGoBack) {
      await _controller.goBack();
      await _updateNavigationState();
    }
  }

  Future<void> _goForward() async {
    if (_canGoForward) {
      await _controller.goForward();
      await _updateNavigationState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        key: const Key('webview_appbar'),
        title: Text(
          'Web Storefront',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        actions: [
          // Back button
          IconButton(
            key: const Key('webview_back_button'),
            icon: Icon(
              Icons.arrow_back_ios,
              color: _canGoBack ? AppColors.onPrimary : AppColors.onPrimary.withOpacity(0.3),
            ),
            onPressed: _canGoBack ? _goBack : null,
            tooltip: 'Go back',
          ),
          // Forward button
          IconButton(
            key: const Key('webview_forward_button'),
            icon: Icon(
              Icons.arrow_forward_ios,
              color: _canGoForward ? AppColors.onPrimary : AppColors.onPrimary.withOpacity(0.3),
            ),
            onPressed: _canGoForward ? _goForward : null,
            tooltip: 'Go forward',
          ),
          // Refresh button
          IconButton(
            key: const Key('webview_refresh_button'),
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          // WebView content
          if (!_hasError)
            WebViewWidget(
              key: const Key('webview_widget'),
              controller: _controller,
            ),

          // Error state
          if (_hasError)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load web page',
                      key: const Key('webview_error_title'),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage,
                      key: const Key('webview_error_message'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      key: const Key('webview_retry_button'),
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: AppColors.surface,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Troubleshooting',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '1. Make sure your web server is running\n'
                              '2. Check that WEB_BASE_URL in .env is correct\n'
                              '3. For localhost, ensure the URL matches your server',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Loading indicator
          if (_isLoading && !_hasError)
            Container(
              key: const Key('webview_loading_indicator'),
              color: AppColors.background.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading web storefront...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
