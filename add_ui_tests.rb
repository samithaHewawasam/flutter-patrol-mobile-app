require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the Runner target
runner_target = project.targets.find { |t| t.name == 'Runner' }

# Create the UI test target
ui_test_target = project.new_target(:ui_test_bundle, 'RunnerUITests', :ios, '13.0')

# Set the test target
ui_test_target.product_reference.path = 'RunnerUITests.xctest'

# Add source files
ui_tests_group = project.main_group.find_subpath('RunnerUITests', true)
ui_tests_group.set_source_tree('<group>')

test_file = ui_tests_group.new_file('RunnerUITests/RunnerUITests.m')
ui_test_target.add_file_references([test_file])

# Add Info.plist
info_plist = ui_tests_group.new_file('RunnerUITests/Info.plist')

# Set build settings
ui_test_target.build_configurations.each do |config|
  config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.kodez.shoppingApp.RunnerUITests'
  config.build_settings['INFOPLIST_FILE'] = 'RunnerUITests/Info.plist'
  config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
  config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
  config.build_settings['TEST_TARGET_NAME'] = 'Runner'
  config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
end

# Add dependency on Runner
ui_test_target.add_dependency(runner_target)

# Save the project
project.save

puts "✅ Successfully added RunnerUITests target to Xcode project"
