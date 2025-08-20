# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'

target 'AllScanner' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  pod 'Reachability'
  pod 'Alamofire'
  pod 'IQKeyboardManagerSwift'
	pod 'WeScan'
	pod 'SwiftyStoreKit'
 	pod 'PDFGenerator'
  pod 'TLPhotoPicker'
  pod 'Toast-Swift', '~> 5.0.1'
  pod 'IQKeyboardManagerSwift'
  pod 'PixelEngine'
  pod 'PixelEditor'
  pod 'PDFGenerator'
  pod 'SimplePDF'
  pod 'SVProgressHUD'
  pod 'UberSignature'
  pod 'Google-Mobile-Ads-SDK'
  pod 'FBAudienceNetwork'
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  pod 'FirebasePerformance'
  pod 'Firebase/RemoteConfig'
  pod 'Firebase/Database'

  # Pods for AllScanner

  target 'AllScannerTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'AllScannerUITests' do
    # Pods for testing
  end

end
post_install do |installer|
      installer.pods_project.targets.each do |target|
          target.build_configurations.each do |config|
          xcconfig_path = config.base_configuration_reference.real_path
          xcconfig = File.read(xcconfig_path)
          xcconfig_mod = xcconfig.gsub(/DT_TOOLCHAIN_DIR/, "TOOLCHAIN_DIR")
          File.open(xcconfig_path, "w") { |file| file << xcconfig_mod }
          end
      end
  end
