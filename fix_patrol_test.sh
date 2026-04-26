#!/bin/bash
# Workaround script for Patrol CLI path resolution bug

# Step 1: Generate the test bundle (will fail but creates the file)
patrol test --target integration_test/app_test.dart -d "$1" --verbose 2>&1 | tee /tmp/patrol_output.log &
PATROL_PID=$!

# Step 2: Wait for test_bundle.dart to be generated
echo "Waiting for test_bundle.dart to be generated..."
while [ ! -f "patrol_test/test_bundle.dart" ]; do
  sleep 0.5
done

# Step 3: Fix the import path
echo "Fixing import path in test_bundle.dart..."
sed -i.bak "s|import 'Users/samithahewawasam/Documents/workspace/kodez/flutter_app/integration_test/|import '../integration_test/|g" patrol_test/test_bundle.dart

# Step 4: Kill the original patrol process if it's still running
kill $PATROL_PID 2>/dev/null || true

# Step 5: Now run patrol build and test commands manually
echo "Building with fixed test_bundle.dart..."
cd ios
xcodebuild build-for-testing \
  -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination "id=$1" \
  -derivedDataPath ../build/ios_integ \
  OTHER_SWIFT_FLAGS='$(inherited) -D PATROL_ENABLED' \
  OTHER_CFLAGS='$(inherited) -D FULL_ISOLATION=0 -D CLEAR_PERMISSIONS=0'

echo "Build complete!"
