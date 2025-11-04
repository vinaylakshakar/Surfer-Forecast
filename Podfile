# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'
use_frameworks!
target 'surfable' do
  # Comment the next line if you're not using Swift and don't want to use dynamic frameworks

  # Pods for surfable

pod 'SwiftRangeSlider'
pod 'HGCircularSlider'
pod 'Alamofire', '~> 4.0'
pod 'SDWebImage'
pod 'iProgressHUD'
pod 'FBSDKCoreKit'
pod 'FBSDKShareKit'
pod 'FBSDKLoginKit'
pod 'FBSDKPlacesKit'
pod 'PMAlertController'
pod 'Firebase/Analytics'
pod 'Fabric', '~> 1.10.2'
pod 'Crashlytics', '~> 3.14.0'
pod 'Firebase/Performance'
pod 'Segment-Mixpanel'
pod 'Segment-MoEngage'
pod 'Segment-Branch'
pod 'Purchases', '3.2.2'

 target "NotificationServices" do
    pod 'MORichNotification','~>3.0.0'
 #end
#The following code will only be required for Swift project
#post_install do |installer|
#  installer.pods_project.targets.each do |target|
#    target.build_configurations.each do |config|
#      if target.name == "MoEngage-iOS-SDK"
#        config.build_settings["OTHER_LDFLAGS"] = '$(inherited) "-ObjC"'
#      end
#    end
#  end
  
  post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['APPLICATION_EXTENSION_API_ONLY'] = 'No'
       end
    end
  end
end

  target 'surfableTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'surfableUITests' do
    inherit! :search_paths
    # Pods for testing
  end
end

