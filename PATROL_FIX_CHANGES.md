# Patrol CLI Bug Fix - Complete Changes

## ✅ Fix Successfully Applied and Tested

### Changed Files

#### 1. `lib/src/test_bundler.dart`

**Change #1: Fix `_normalizeTestPath` method (line ~300)**
```dart
String _normalizeTestPath(String testDirectory, String testFilePath) {
  // NEW: If testFilePath is absolute, make it relative to the test bundle location
  if (_fs.path.isAbsolute(testFilePath)) {
    final bundleDir = _fs.path.join(_projectRoot.path, testDirectory);
    final relativeToBundleDir = _fs.path.relative(
      testFilePath,
      from: bundleDir,
    );
    // Dart source code uses forward slash.
    return relativeToBundleDir.replaceAll(_fs.path.separator, '/');
  }

  // Handle relative paths (original code continues...)
  var relativeTestFilePath = testFilePath.replaceAll(
    _projectRoot.childDirectory(testDirectory).absolute.path,
    '',
  );

  if (relativeTestFilePath.startsWith(testDirectory)) {
    relativeTestFilePath = relativeTestFilePath.replaceFirst(
      testDirectory,
      '',
    );
  }

  if (relativeTestFilePath.startsWith(_fs.path.separator)) {
    relativeTestFilePath = relativeTestFilePath.substring(1);
  }

  // Dart source code uses forward slash.
  return relativeTestFilePath.replaceAll(_fs.path.separator, '/');
}
```

**Change #2: Fix `_createTestName` method (line ~336)**
```dart
String _createTestName(String testDirectory, String relativeTestFilePath) {
  var testName = relativeTestFilePath
      .replaceFirst('$testDirectory${_fs.path.separator}', '')
      // NEW: Remove leading ../ sequences which are not valid in Dart identifiers
      .replaceAll(RegExp(r'^\.\./'), '')
      .replaceAll('../', '')
      .replaceAll('/', '__');

  testName = testName.substring(0, testName.length - 5);
  return testName;
}
```

#### 2. `test/test_bundler_test.dart`

**Added regression test (after line ~92)**
```dart
test('generates imports from absolute paths outside test directory', () {
  // Regression test for import path bug (GitHub issue #3021)
  // When test files are in a different directory than the test bundle,
  // imports should use relative paths with ../ navigation

  // given
  fs.directory('integration_test').createSync();

  final tests = [
    fs.path.join(
      platform.home,
      'awesome_app',
      'integration_test',
      'app_test.dart',
    ),
  ];

  // when
  final imports = testBundler.generateImports(testDirectory, tests);

  /// then
  expect(imports, "import '../integration_test/app_test.dart' as integration_test__app_test;");
});
```

## Verification

### ✅ Test 1: Generate test bundle
```bash
patrol build ios --target integration_test/app_test.dart
```
**Result:** Test bundle generated successfully with correct import

### ✅ Test 2: Verify generated import
```dart
// Generated import in patrol_test/test_bundle.dart:
import '../integration_test/app_test.dart' as integration_test__app_test;
```
**Result:** Import path is correct (uses `../` relative path)

### ✅ Test 3: Compile the generated bundle
```bash
flutter build ios --no-codesign --debug --simulator --target patrol_test/test_bundle.dart
```
**Result:** Build succeeded ✓

## Before vs After

### Before (BROKEN)
```dart
// patrol_test/test_bundle.dart
import 'Users/samithahewawasam/.../integration_test/app_test.dart' as Users__samithahewawasam__...; // ❌ Invalid
```
**Error:** `No such file or directory`

### After (FIXED)
```dart
// patrol_test/test_bundle.dart
import '../integration_test/app_test.dart' as integration_test__app_test; // ✅ Valid
```
**Result:** Compiles successfully

## How to Use the Fix

The fix is already applied to your local Patrol CLI installation at:
```
~/.pub-cache/hosted/pub.dev/patrol_cli-4.3.1/lib/src/test_bundler.dart
```

Simply run:
```bash
patrol test --target integration_test/app_test.dart -d <device-id>
```

The tests will now build and run without the import path error!

## Next Steps

To make this fix permanent:
1. Submit a PR to https://github.com/leancodepl/patrol
2. Wait for next Patrol CLI release
3. Update with: `patrol update`

For now, the fix in your local `.pub-cache` will work for all your projects!
