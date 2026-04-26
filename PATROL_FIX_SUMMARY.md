# Patrol CLI Bug Fix Summary

## Problem
When running `patrol build ios` or `patrol test`, the generated `test_bundle.dart` contained invalid Dart imports for absolute file paths:

```dart
// BROKEN - Missing leading /
import 'Users/username/path/to/project/integration_test/app_test.dart';
```

This caused compilation to fail with:
```
Error: Error when reading 'patrol_test/Users/username/path/to/project/integration_test/app_test.dart': No such file or directory
```

## Root Cause
Two bugs in `lib/src/test_bundler.dart`:

1. **`_normalizeTestPath` method (line 332-334):** When given an absolute path that couldn't be made relative to the test directory, it would blindly strip the leading `/`:
   ```dart
   if (relativeTestFilePath.startsWith(_fs.path.separator)) {
     relativeTestFilePath = relativeTestFilePath.substring(1);  // BUG!
   }
   ```

2. **`_createTestName` method (line 339):** Didn't handle `../` in paths, creating invalid identifiers like `..__integration_test__app_test`.

## Solution

### Fix #1: Proper relative path calculation in `_normalizeTestPath`
```dart
String _normalizeTestPath(String testDirectory, String testFilePath) {
  // If testFilePath is absolute, make it relative to the test bundle location
  if (_fs.path.isAbsolute(testFilePath)) {
    final bundleDir = _fs.path.join(_projectRoot.path, testDirectory);
    final relativeToBundleDir = _fs.path.relative(
      testFilePath,
      from: bundleDir,
    );
    // Dart source code uses forward slash.
    return relativeToBundleDir.replaceAll(_fs.path.separator, '/');
  }
  // ... rest of method unchanged ...
}
```

### Fix #2: Strip `../` from test names in `_createTestName`
```dart
String _createTestName(String testDirectory, String relativeTestFilePath) {
  var testName = relativeTestFilePath
      .replaceFirst('$testDirectory${_fs.path.separator}', '')
      // Remove leading ../ sequences which are not valid in Dart identifiers
      .replaceAll(RegExp(r'^\.\./'), '')
      .replaceAll('../', '')
      .replaceAll('/', '__');

  testName = testName.substring(0, testName.length - 5);
  return testName;
}
```

## Result

### Before (BROKEN):
```dart
import 'Users/samithahewawasam/Documents/workspace/kodez/flutter_app/integration_test/app_test.dart' as Users__samithahewawasam__Documents__workspace__kodez__flutter_app__integration_test__app_test;
```

### After (FIXED):
```dart
import '../integration_test/app_test.dart' as integration_test__app_test;
```

## Testing
Tested with:
- `patrol build ios --target integration_test/app_test.dart` ✅
- `flutter build ios --target patrol_test/test_bundle.dart` ✅
- Verified the generated import compiles successfully ✅

## Cross-Platform Compatibility
The fix uses Dart's `path` package utilities (`path.isAbsolute()`, `path.relative()`, `path.join()`), which handle platform differences automatically:
- macOS/Linux: `/Users/...` → `../integration_test/app_test.dart`
- Windows: `C:\Users\...` → `../integration_test/app_test.dart`

## Files Modified
- `~/.pub-cache/hosted/pub.dev/patrol_cli-4.3.1/lib/src/test_bundler.dart`
  - `_normalizeTestPath` method (added absolute path handling)
  - `_createTestName` method (added `../` stripping)

## Next Steps
1. Submit this fix as a pull request to https://github.com/leancodepl/patrol
2. Reference issue #3021 (similar Windows path bug)
3. Add unit tests to prevent regression
