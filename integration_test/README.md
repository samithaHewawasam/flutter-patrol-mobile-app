# E2E Testing with Patrol

This directory contains end-to-end tests for the Shopping App using Patrol.

## Prerequisites

1. **Patrol CLI installed** (already done):
   ```bash
   dart pub global activate patrol_cli
   ```

2. **React development server running** on `http://localhost:3000`:
   ```bash
   cd /Users/samithahewawasam/Documents/workspace/kodez/products-webapp
   npm start
   ```

3. **Add Patrol CLI to PATH** (add to your `~/.zshrc` or `~/.bashrc`):
   ```bash
   export PATH="$PATH:$HOME/.pub-cache/bin"
   ```

## Running Tests

### iOS Simulator

1. Start an iOS simulator
2. Make sure the React server is running on `http://localhost:3000`
3. Run the tests:
   ```bash
   patrol test --target integration_test/app_test.dart
   ```

### Android Emulator

1. Start an Android emulator
2. Make sure the React server is running on `http://localhost:3000`
3. For Android, you may need to configure network access:
   ```bash
   # Allow localhost access on Android emulator
   adb reverse tcp:3000 tcp:3000
   ```
4. Run the tests:
   ```bash
   patrol test --target integration_test/app_test.dart
   ```

### Run Specific Test

To run a specific test case:
```bash
patrol test --target integration_test/app_test.dart --name "Shopping app e2e tests"
```

### Development Mode (Hot Reload)

For faster test development with hot reload:
```bash
patrol develop --target integration_test/app_test.dart
```

## Test Coverage

The test suite includes:

1. **Navigation Tests**
   - Navigate between Home, Products, Favorites, and Profile tabs
   - Verify correct screen content

2. **Products WebView Tests**
   - Verify webview loads correctly
   - Test refresh functionality
   - Wait for content to load

3. **Home Screen Tests**
   - Verify featured products display
   - Test scrolling functionality

4. **Favorites Screen Tests**
   - Verify empty state display

## Troubleshooting

### WebView not loading
- Ensure React dev server is running on `http://localhost:3000`
- Check that `NSAppTransportSecurity` is configured in `ios/Runner/Info.plist`
- For Android, ensure `INTERNET` permission is in `AndroidManifest.xml`

### Tests timing out
- Increase wait times in tests: `await Future.delayed(const Duration(seconds: 5));`
- Check webview loads correctly in the app first

### Patrol CLI not found
- Make sure `$HOME/.pub-cache/bin` is in your PATH
- Restart your terminal after adding to PATH

## Additional Commands

Check installed devices:
```bash
patrol devices
```

Check Patrol setup:
```bash
patrol doctor
```

Update Patrol CLI:
```bash
patrol update
```

## Documentation

- [Patrol Documentation](https://patrol.leancode.co)
- [Patrol GitHub](https://github.com/leancodepl/patrol)
