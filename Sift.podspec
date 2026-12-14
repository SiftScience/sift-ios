# DEPRECATED: CocoaPods support is being sunset.
#
# 2.2.7 is the last version published to the CocoaPods trunk. Do NOT run
# `pod trunk push` for new releases (2.2.8 was the first release not
# published there).
#
# This file is kept only for the temporary git-source workaround described
# in README.md (`pod 'Sift', :git => ..., :tag => ...`). Keep `spec.version`
# in sync with `_sdkVersion` in Sift/Sift.m until CocoaPods support is
# dropped and this file is removed.
Pod::Spec.new do |spec|
  spec.name = 'Sift'
  spec.version = '2.2.8'
  spec.authors = 'Sift Science'
  spec.license = {
    :type => 'MIT',
    :file => 'LICENSE',
  }
  spec.homepage = 'https://github.com/SiftScience/sift-ios'
  spec.source = {
    :git => 'https://github.com/SiftScience/sift-ios.git',
    :tag => "v#{spec.version.to_s}",
  }
  spec.summary = 'Machine learning fraud detection and prevention'

  # Platform
  spec.platform = :ios
  spec.ios.deployment_target = '15.0'
  spec.ios.resource_bundles = {"Sift" => ["PrivacyInfo.xcprivacy"]}

  # Build settings
  spec.ios.frameworks = [
    'CoreLocation',
    'CoreMotion',
    'CoreTelephony',
    'Foundation',
    'UIKit',
  ]

  # File patterns
  spec.source_files = 'Sift/*.{h,m}', 'Sift/Vendor/*.{h,m}'
  spec.public_header_files = [
    'Sift/SiftCompatibility.h',
    'Sift/SiftEvent.h',
    'Sift/SiftQueueConfig.h',
    'Sift/Sift.h',
  ]
end
