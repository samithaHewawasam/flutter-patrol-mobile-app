#!/bin/bash
# Workaround script for Patrol CLI v4.3.1 import path bug on macOS
# Usage: ./run_patrol_tests.sh [device-id]

set -e

DEVICE_ID=${1:-"E7E12833-38D9-4826-B10B-8F8F5A713B0D"}

echo "🔧 Generating test bundle..."
rm -rf patrol_test
patrol build ios --target integration_test/app_test.dart 2>/dev/null || true

echo "🔧 Fixing import path bug..."
sed -i.bak "s|import 'integration_test/|import '../integration_test/|g" patrol_test/test_bundle.dart
rm -f patrol_test/test_bundle.dart.bak

echo "🏗️  Building iOS app for simulator..."
flutter build ios --no-codesign --debug --simulator \
  --target patrol_test/test_bundle.dart \
  --dart-define=INTEGRATION_TEST_SHOULD_REPORT_RESULTS_TO_NATIVE=false \
  --dart-define=PATROL_TEST_LABEL_ENABLED=true \
  --dart-define=PATROL_TEST_DIRECTORY=patrol_test \
  --dart-define=PATROL_TEST_SERVER_PORT=8081 \
  --dart-define=PATROL_APP_SERVER_PORT=8082 \
  --dart-define=COVERAGE_ENABLED=false

echo "🏗️  Building test bundle with xcodebuild..."
cd ios
xcodebuild build-for-testing \
  -workspace Runner.xcworkspace \
  -scheme RunnerUITests \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath ../build/ios_integ \
  OTHER_SWIFT_FLAGS='$(inherited) -D PATROL_ENABLED' \
  OTHER_CFLAGS='$(inherited) -D FULL_ISOLATION=0 -D CLEAR_PERMISSIONS=0'

echo ""
echo "✅ Build complete! Now running tests..."
echo ""

# Find the xctestrun file dynamically
XCTESTRUN=$(find ../build/ios_integ/Build/Products -name "*.xctestrun" -type f | head -1)

if [ -z "$XCTESTRUN" ]; then
  echo "❌ Error: No xctestrun file found"
  exit 1
fi

echo "Using xctestrun: $(basename $XCTESTRUN)"

xcodebuild test-without-building \
  -xctestrun "$XCTESTRUN" \
  -destination "id=$DEVICE_ID" \
  -only-testing:RunnerUITests

cd ..
echo ""
echo "✅ Tests completed!"
