# Flutter Product Selling App

A production-ready Flutter application demonstrating integration between native UI and WebView content, with comprehensive Patrol integration testing.

## 🎯 Overview

This app showcases:

- **Native Flutter UI**: Product listing and detail screens with Material Design 3
- **WebView Integration**: Embedded web-based storefront
- **Environment Configuration**: `.env` based configuration management
- **Clean Architecture**: Organized feature-based structure
- **Patrol Testing**: Comprehensive integration tests covering native UI, WebView, and hybrid flows

## 📱 Features

### Native UI Components

- **Product List Page**: Grid layout with category filtering
- **Product Detail Page**: Full product information with images, ratings, and descriptions
- **Category Filtering**: Electronics, Fashion, Home & Living, Sports
- **Smooth Navigation**: Native Flutter routing between screens

### WebView Integration

- **Web Storefront**: Loads external web-based product catalog
- **Navigation Controls**: Back, forward, and refresh functionality
- **Loading States**: Visual indicators for loading content
- **Error Handling**: Graceful error display with troubleshooting tips

### Testing

- **5 Comprehensive Test Suites**: Covering all major user flows
- **Patrol Integration**: Native UI and WebView interaction testing
- **iOS Simulator Compatible**: Optimized for iOS development workflow

## 🏗️ Architecture

```
lib/
├── config/
│   └── env.dart                    # Environment configuration
├── features/
│   ├── products/
│   │   ├── product_list_page.dart  # Product listing screen
│   │   └── product_detail_page.dart # Product detail screen
│   └── webview/
│       └── webview_page.dart       # WebView screen
├── models/
│   ├── product.dart                # Product data model
│   └── user.dart                   # User data model
├── data/
│   └── sample_products.dart        # Sample product data (28 products)
├── utils/
│   └── constants.dart              # App constants (colors, strings)
└── main.dart                       # App entry point
```

## 🚀 Getting Started

### Prerequisites

- **Flutter**: 3.41.7 or later (stable channel)
- **Dart**: 3.11.5 or later
- **iOS**: Xcode 26.4.1 (for iOS development)
- **Patrol CLI**: For running integration tests

### Installation

1. **Clone the repository**

   ```bash
   cd flutter_app
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Set up environment variables**

   Create a `.env` file in the root directory:

   ```bash
   cp .env.example .env
   ```

   Edit `.env` and configure your web server URL:

   ```env
   WEB_BASE_URL=http://localhost:3000
   ```

   > **Note**: For iOS simulator, use `http://localhost:<PORT>`. For Android emulator, you may need to use `http://10.0.2.2:<PORT>` instead.

4. **Verify setup**

   ```bash
   flutter doctor
   ```

   Ensure all required components are installed.

## 🎮 Running the App

### Run on iOS Simulator

```bash
flutter run
```

### Run on specific device

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

### Build for release

```bash
# iOS
flutter build ios

# Android
flutter build apk
```

## 🧪 Running Tests

### Install Patrol CLI

If you haven't installed Patrol CLI yet:

```bash
# Install Patrol CLI
dart pub global activate patrol_cli

# Or via Homebrew (macOS)
brew install patrol
```

### Run Integration Tests

```bash
# Run all Patrol tests
patrol test -t integration_test/app_test.dart

# Run on specific device
patrol test -t integration_test/app_test.dart -d <device_id>

# Run with verbose output
patrol test -t integration_test/app_test.dart --verbose
```

### Test Coverage

The integration tests cover:

1. **Native UI Navigation**: Product list → Product detail
2. **WebView Functionality**: Loading, navigation controls, error handling
3. **Hybrid Flow**: Native → WebView → Back to native
4. **Product List Scrolling**: Grid scrolling and multiple product access
5. **Category Filtering**: All category filters functionality

## 🌐 WebView Setup

### For Development

The app loads a web page from the URL specified in `.env`. For local development:

1. **Start your web server** (example using products-webapp):

   ```bash
   cd ../products-webapp
   npm install
   npm run dev
   ```

   This typically starts a server at `http://localhost:3000`

2. **Ensure .env matches**:

   ```env
   WEB_BASE_URL=http://localhost:3000
   ```

3. **Run the Flutter app**

   The WebView will load your local web server.

### For Production

Update `.env` with your production URL:

```env
WEB_BASE_URL=https://your-production-domain.com
```

## 📝 Environment Variables

| Variable       | Description                           | Example                  |
|----------------|---------------------------------------|--------------------------|
| WEB_BASE_URL   | URL for the web-based storefront      | http://localhost:3000    |

## 🎨 Design System

The app uses Material Design 3 with a custom color scheme:

- **Primary Color**: Purple (#6200EE)
- **Secondary Color**: Teal (#03DAC6)
- **Typography**: Inter font family (via Google Fonts)
- **Border Radius**: Consistent rounded corners (8px, 12px)

## 📦 Key Dependencies

| Package           | Version | Purpose                              |
|-------------------|---------|--------------------------------------|
| flutter_dotenv    | ^5.1.0  | Environment variable management      |
| webview_flutter   | ^4.10.0 | WebView integration                  |
| google_fonts      | ^8.0.2  | Typography (Inter font)              |
| provider          | ^6.1.2  | State management (if needed)         |
| patrol            | ^4.5.0  | Integration testing framework        |

## 🛠️ Development

### Adding New Products

Edit `lib/data/sample_products.dart` to add more products:

```dart
const Product(
  id: '29',
  name: 'Your Product Name',
  description: 'Product description',
  price: 99.99,
  imageUrl: 'https://via.placeholder.com/300x300',
  category: 'Electronics',
  rating: 4.5,
),
```

### Adding New Categories

1. Update category list in `product_list_page.dart`:

   ```dart
   final List<String> _categories = [
     'All',
     'Electronics',
     'Fashion',
     'Home & Living',
     'Sports',
     'Your New Category', // Add here
   ];
   ```

2. Add products with the new category in `sample_products.dart`

### Customizing Theme

Update colors in `lib/utils/constants.dart`:

```dart
class AppColors {
  static const primary = Color(0xFF6200EE);
  // ... modify colors
}
```

## 🔍 Troubleshooting

### WebView not loading

**Issue**: WebView shows error or blank screen

**Solutions**:

1. Verify web server is running: `curl http://localhost:3000`
2. Check `.env` file exists and has correct URL
3. For iOS simulator, ensure using `http://localhost:PORT`
4. Check Xcode console for WebView errors

### Patrol tests failing

**Issue**: Tests fail to run or complete

**Solutions**:

1. Ensure Patrol CLI is installed: `patrol --version`
2. Clean build: `flutter clean && flutter pub get`
3. Restart simulator/emulator
4. Check iOS Scheme configuration (should use Debug)
5. Verify no other instances of app running

### Environment not loading

**Issue**: App crashes or shows environment error

**Solutions**:

1. Verify `.env` file exists in project root
2. Check `pubspec.yaml` includes `.env` in assets
3. Run `flutter clean` and rebuild
4. Check for syntax errors in `.env` file

### iOS Build Issues

**Issue**: Build fails on iOS

**Solutions**:

1. Update CocoaPods: `pod repo update`
2. Clean pods: `cd ios && pod deintegrate && pod install`
3. Check Xcode version compatibility
4. Verify iOS Deployment Target (11.0+)

## 📱 Platform Support

- ✅ **iOS**: Fully supported (iOS 11.0+)
- ✅ **Android**: Supported (API 21+)
- ⚠️ **Web**: Limited (WebView not available on Flutter web)
- ⚠️ **Desktop**: Experimental

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add/update tests as needed
5. Run tests: `patrol test`
6. Submit a pull request

## 📄 License

This project is for demonstration purposes.

## 🔗 Related Projects

- **products-webapp**: Web-based storefront loaded in WebView
- **Patrol**: Flutter integration testing framework

## 📞 Support

For issues or questions:

1. Check the troubleshooting section above
2. Review Patrol documentation: https://patrol.leancode.co
3. Review Flutter WebView documentation: https://pub.dev/packages/webview_flutter

## 🎯 Next Steps

Potential enhancements:

- [ ] Add shopping cart functionality
- [ ] Implement product search
- [ ] Add user authentication
- [ ] Persist favorites locally
- [ ] Add product reviews and comments
- [ ] Implement deep linking between native and web
- [ ] Add analytics tracking
- [ ] Implement push notifications

---

**Built with Flutter 💙 | Tested with Patrol 🚦**
