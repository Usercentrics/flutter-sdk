# This podspec is NOT an install path. The native iOS SDK (UsercentricsUI and Usercentrics 2.37.0
# and later) is not published on the CocoaPods trunk, which is read-only, and CocoaPods is not
# supported: the plugin is installed with Swift Package Manager, see usercentrics_sdk/Package.swift.
# The file stays on purpose. Without it, Flutter versions before 3.47 skip the plugin silently when
# Swift Package Manager is turned off, and the app builds without the Usercentrics native code. With
# it, `pod install` fails on the missing UsercentricsUI pod. Keep s.version in sync with Package.swift.
Pod::Spec.new do |s|
  s.name             = 'usercentrics_sdk'
  s.version = '2.36.0'
  s.summary          = 'Usercentrics Flutter SDK.'
  s.description      = <<-DESC
  Usercentrics Flutter SDK.
                       DESC
  s.homepage         = 'https://docs.usercentrics.com/cmp_in_app_sdk/latest/'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Usercentrics' => 'developer@usercentrics.com' }
  s.source           = { :path => '.' }
  s.source_files = 'usercentrics_sdk/Sources/usercentrics_sdk/**/*'
  s.dependency 'Flutter'
  s.dependency 'UsercentricsUI', "#{s.version}"
  s.platform = :ios
  s.ios.deployment_target = '11.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.3'
end
