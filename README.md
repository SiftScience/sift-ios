## Sift iOS SDK

### Integration guide

Here is how to integrate with Sift iOS SDK into your Objective-C iOS app
project (for Swift projects the steps are pretty similar).

#### Installing the library

Requirements: iOS 15.0+, Xcode 13+ (Swift Package Manager integration requires swift-tools-version 5.5)

You may get the SDK into your iOS project through [Swift Package Manager](https://github.com/apple/swift-package-manager) (recommended) or [Carthage](https://github.com/Carthage/Carthage).
CocoaPods is deprecated: `2.2.7` is the last version on the CocoaPods trunk (see below).

Through Swift Package Manager:

* Inside the root project folder, ​create Swift package with type executable: `swift package init --type executable` .
This will create initial files and folders including hidden​ `​.gitignore​` ​and `.build/​`.

* Add dependencies in Package.swift: ​`open Package.swift`.
  
  ```
    // swift-tools-version:5.5
    // The swift-tools-version declares the minimum version of Swift required to build this package.
    import​ ​PackageDescription
    
    let package = Package(
        name: "exampleApp",
        platforms: [.iOS(.v15)], // sift-ios requires iOS 15.0 or later.
        dependencies: [
            // Dependencies declare other packages that this package depends on.
            ​// .package(url: /* package url */, from: "1.0.0"),
            .​package​(​url​: "https://github.com/SiftScience/sift-ios.git"​, ​from​: "2.2.8"​)
        ],
        ​targets​: [
            ​// Targets are the basic building blocks of a package. A target can define a module or a test suite.
            ​// Targets can depend on other targets in this package, and on products in packages which this package depends on.
            ​.target(
                name: "exampleApp",
                dependencies: ["sift-ios"]), // Don’t forget to add sift-ios in target dependencies.
            .testTarget(
                name: "exampleAppTests",
                dependencies: ["exampleApp"]),
        ] 
    )
  ```
* Save `Package.swift` file, Xcode will build the package.swift or else ​`swift package generate-xcodeproj`
(Xcode project is generated and excluded from git by default). 
You can also use your xcconfig file: ​`swift package generate-xcodeproj --xcconfig-overrides Config.xcconfig`

Through Carthage:

* Add this to your `Cartfile`: `github "SiftScience/sift-ios"` (this
  uses the latest version).

* Run `carthage update`.

Through CocoaPods (deprecated):

> **CocoaPods support is deprecated.** The CocoaPods trunk no longer
> accepts new releases, so `2.2.7` is the last version published to the
> CocoaPods trunk. `2.2.8` and later are available only via Swift Package
> Manager, Carthage, or the temporary git-source workaround below.
> `Sift.podspec` and CocoaPods support will be removed in a future release.
> Please migrate to Swift Package Manager or Carthage.

* Add one of the following to your `Podfile`:

  * From the CocoaPods trunk (last trunk version, supports iOS 12.0+):

    ```ruby
    pod 'Sift', '~> 2.2.7'
    ```

  * **Temporary workaround:** directly from this repository (newer
    versions, iOS 15.0+):

    ```ruby
    pod 'Sift', :git => 'https://github.com/SiftScience/sift-ios.git', :tag => 'v2.2.8'
    ```

    This is not a supported installation method. It only works for
    release tags that still include `Sift.podspec`, and it will stop
    working once `Sift.podspec` and CocoaPods support are removed in a
    future release. Plan to migrate to Swift Package Manager or Carthage.

* Run `pod install`.

Recommended steps:

* Add this to your application's `Info.plist` file:

  ```
  <key>LSApplicationQueriesSchemes</key>
  <array>
    <string>cydia</string>
  </array>
  ```

  We detect jailbroken devices with various signals and one of them is
  whether Cydia is installed.  Since iOS 9, you have to whitelist URL
  schemes you would like to check, and this just adds Cydia to the list.

#### Initializing the library

The SDK works in the background and so you have to initialize it when
your app starts.  It usually makes most sense to initialize the SDK in
`application:didFinishLaunchingWithOptions:`.

Here is what you would do within `AppDelegate.m`:

* Add `#import "Sift/Sift.h"`.

* Add the `application:didFinishLaunchingWithOptions:` instance method
  if it doesn't exist, and insert this code snippet (replacing the placeholder
  strings with your Sift account credentials):

  ```
  Sift *sift = [Sift sharedInstance];
  [sift setAccountId:@"YOUR_ACCOUNT_ID"];
  [sift setBeaconKey:@"YOUR_JAVASCRIPT_SNIPPET_KEY"];
  ```
  
* If your app uses user location data but you do not want send it to
  Sift, add this line:
  ```
  [sift setDisallowCollectingLocationData:YES];
  ```

#### Tracking users

Sift needs the user ID to track the user using this app. Once the user ID
is available (for example, after user has logged in), please set the
user ID:

```
[[Sift sharedInstance] setUserId:@"USER_ID"];
```

If a user logs out, unset the user ID by invoking:

```
[[Sift sharedInstance] unsetUserId];
```

### License

The Sift iOS SDK is distributed under the MIT license. See the file LICENSE for details.

The Sift iOS SDK  includes Charcoal Design's GZIP library, distributed under the permissive zlib license.  See the files Sift/Vendor/NSData+GZIP.h and Sift/Vendor/NSData+GZIP.m for details.
