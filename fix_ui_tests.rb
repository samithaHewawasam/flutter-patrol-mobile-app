require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the RunnerUITests target
ui_test_target = project.targets.find { |t| t.name == 'RunnerUITests' }

if ui_test_target
  # Fix build settings
  ui_test_target.build_configurations.each do |config|
    config.build_settings['PRODUCT_NAME'] = 'RunnerUITests'
    config.build_settings['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.kodez.shoppingApp.RunnerUITests'
    config.build_settings['INFOPLIST_FILE'] = 'RunnerUITests/Info.plist'
    config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
    config.build_settings['TARGETED_DEVICE_FAMILY'] = '1,2'
    config.build_settings['TEST_TARGET_NAME'] = 'Runner'
    config.build_settings['CODE_SIGN_STYLE'] = 'Automatic'
    config.build_settings['LD_RUNPATH_SEARCH_PATHS'] = '$(inherited) @executable_path/Frameworks @loader_path/Frameworks'
  end
  
  project.save
  puts "✅ Fixed RunnerUITests target configuration"
else
  puts "❌ RunnerUITests target not found"
  exit 1
end
