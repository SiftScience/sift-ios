## How to release

We use semantic versioning, and release the SDK through both Swift Package Manager
and Carthage. CocoaPods is deprecated: `2.2.7` is the last version on the
CocoaPods trunk; `2.2.8` and later are available only via Swift Package
Manager, Carthage, or the git-source CocoaPods workaround described in
`README.md`. Here are the basic steps for releasing SDK:

* Open `Sift/Sift.m` and update `_sdkVersion` property.

* Update `spec.version` of `Sift.podspec` to match. Keep doing this until
  CocoaPods support is dropped and `Sift.podspec` is removed: users on the
  git-source CocoaPods workaround depend on it. Do not publish to the
  CocoaPods trunk (`2.2.8` was the first release not published there).

* Update `CHANGELOG.md` (it's time for you to review changes since last
  release and write up a summary).

* (Optional) Update `spec.public_header_files` or `spec.ios.frameworks`
  of `Sift.podspec` (if you have new public headers or depend on new
  frameworks).

* Create a git tag for the release.

* If you make the release in a private git repository, go to `sift-ios`
  and pull the changes from your private repository.


### Things to do after release

You will need to update `HelloSift` app to the new release:

* Enter `HelloSift` directory.

* Update `Cartfile` to the new version.

* Run `carthage update`.

* Check in changes to `Cartfile` and `Cartfile.resolved` file.


### How to test a release candidate before release it

You may test a release candidate with `HelloSift`:

* Enter `HelloSift` directory.

* Change contents of `Cartfile` to something like:
  ```
  github "SiftScience/sift-ios" "master"
  ```

* Run `carthage update` (but don't commit changes to `Cartfile` and
  `Cartfile.resolved` file).
