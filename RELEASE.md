# Release process

How to cut a release of this package (`usercentrics_sdk`). Written after doing
the 2.29.1 release by hand; keep it updated when the process changes.

## 1. Where the version lives

The version number must be bumped **consistently** in all of these files —
grep for the previous version string across the repo to be sure you didn't
miss one:

- `pubspec.yaml` — `version:` field (the Dart/Flutter package version)
- `android/build.gradle` — `usercentrics_version` variable. This is used both
  as the Android library's own version **and** as the version pin for the
  native `com.usercentrics.sdk:usercentrics-ui` dependency
  (`implementation "com.usercentrics.sdk:usercentrics-ui:$usercentrics_version"`).
  This wrapper always tracks the native SDK version 1:1 — there is no
  independent native-SDK-version field.
- `ios/usercentrics_sdk/Package.swift` — the two `exact:` pins, one for
  `usercentrics-spm-ui` and one for `usercentrics-spm-sdk`. Since 2.37.0 this
  is the **only** way the native iOS SDK reaches an app (Swift Package
  Manager); both pins must be the wrapper version.
- `ios/usercentrics_sdk.podspec` — `s.version`. The podspec is **not** an
  install path any more: the native iOS SDK 2.37.0 and later are not on the
  CocoaPods trunk, which is read-only, and CocoaPods is not supported. Keep the
  file anyway and keep its version in sync: with it, an app that has Swift
  Package Manager turned off fails loudly at `pod install`
  (`could not find compatible versions for pod "UsercentricsUI"`). Without it,
  Flutter versions before 3.47 skip the plugin without any error (see
  `podhelper.rb` in the Flutter tool) and the app builds without the
  Usercentrics native code.
- `CHANGELOG.md` — new entry at the top, above the previous latest version.
  Follow the existing format: `### X.Y.Z – <Month> <day>, <year>`, then
  `## Features` / `## Fixes` / `## Chores` sections, each bullet tagged with
  the affected platform/area in bold, e.g. `**[iOS]**`, `**[Android]**`,
  `**[TCF]**`, `**[PUR]**`.

Do **not** bump `example/pubspec.yaml` — that's the sample app's own version
(`1.0.0+1` style), unrelated to the SDK version.

## 2. Before bumping: verify the native SDK version is actually published

Because `android/build.gradle` and `ios/usercentrics_sdk/Package.swift` pin the
*native* Usercentrics SDK to the exact same version number as the wrapper,
bumping the wrapper to a version that hasn't shipped natively yet will break
resolution. Check first:

- Android (Maven Central):
  `curl -s https://repo1.maven.org/maven2/com/usercentrics/sdk/usercentrics-ui/maven-metadata.xml`
  and confirm the target version is listed under `<release>`/`<versions>`.
- iOS (Swift Package Manager): the version must exist as a git tag in both
  native Swift package repositories. Each command must print one line ending in
  `refs/tags/X.Y.Z`:
  `git ls-remote --tags https://bitbucket.org/usercentricscode/usercentrics-spm-sdk X.Y.Z`
  `git ls-remote --tags https://bitbucket.org/usercentricscode/usercentrics-spm-ui X.Y.Z`
  The xcframework zips the tags point to are downloaded when an app resolves
  the package, so the Swift Package Manager example build in section 3 is what
  proves they can be fetched. Do not look at the CocoaPods trunk: the native iOS
  SDK is not published there from 2.37.0.

If either isn't published yet, bumping is premature — wait for the native
release.

## 3. Bump, then regenerate lockfiles

```
flutter pub get                       # repo root
cd example && flutter pub get         # example app
cd example_spm && flutter pub get     # pure Swift Package Manager example app
cd example/ios && pod install         # only for the sample's own pods (see below)
```

`pod install` is there only for the CocoaPods dependency of the `example` app
itself (`FirebaseAnalytics`, for the consent mediation demo). The Usercentrics
pods are gone from `example/ios/Podfile.lock`, so a version bump does not change
that file any more.

**Check that the native iOS SDK resolves through Swift Package Manager** by
building the samples. Swift Package Manager must be enabled in Flutter
(`flutter config --enable-swift-package-manager`; it is on by default from
Flutter 3.44):

```
cd example_spm && flutter build ios --debug --no-codesign --simulator
cd example && flutter build ios --debug --no-codesign --simulator
```

`example_spm` has no Podfile at all, so it is the closest thing to what an app
gets from the published package. The first build fetches `usercentrics-spm-ui`
and `usercentrics-spm-sdk` at the pinned version, so it fails if a pin is wrong or
a native tag or zip is missing. `example` also needs a stub
`example/ios/Runner/GoogleService-Info.plist` (the one `ci.yml` creates; the
file is git-ignored, never commit it).

**Known lockfile churn to expect / ignore:**
- Root `pubspec.lock` does **not** reference the wrapper's own version
  (`grep usercentrics pubspec.lock` returns nothing), so running `flutter pub
  get`/`flutter analyze`/`flutter test` at the root can rewrite unrelated dev
  dependency pins (e.g. `matcher`, `test`, `test_api`, `test_core`) purely
  because of local pub cache/registry drift — this happens even without
  touching any dependency constraint. It reproduces deterministically on
  rerun but is unrelated to the release. Revert it
  (`git checkout -- pubspec.lock`) before committing; don't include it.
- `example/pubspec.lock` and `example_spm/pubspec.lock` legitimately change one
  line each (the wrapper's own pinned version, via `path:` dependency) — those
  are expected and should be committed. Both files can also pick up the same
  kind of dependency-pin drift as the root file when the local Flutter is newer
  than the one that wrote them: keep only the wrapper's version line and revert
  the rest.
- `example/ios/Podfile.lock` should not change in a release (it only lists the
  sample's own pods). If it does, `pod install` a second time and diff again: it
  should be stable (deterministic) on rerun. If it isn't stable, that's worth
  investigating before committing.
- A newer local Flutter also rewrites files that are not part of the release:
  `analysis_options.yaml` (root, `example`, `example_spm`: "Upgrading
  analysis_options.yaml to exclude build and platform directories"), and
  `example/ios/Runner.xcodeproj/project.pbxproj` and
  `example_spm/ios/Runner.xcodeproj/project.pbxproj` (a higher
  `IPHONEOS_DEPLOYMENT_TARGET`, the `[CP] Copy Pods Resources` phases removed by
  `pod install`). Building also leaves untracked `xcshareddata/swiftpm/`
  folders (`Package.resolved`) next to the Xcode projects. Revert or delete all
  of these before committing.

## 4. Run tests before committing

- `flutter analyze` — must be clean.
- `flutter test` — Dart unit tests.
- Android native unit tests: `cd example/android && ./gradlew
  :usercentrics_sdk:test`. Worth a `--rerun-tasks` clean run at least once
  after a native-SDK version bump — Gradle's up-to-date checks don't always
  reliably invalidate on a transitive dependency version change alone.
- iOS native tests: `cd example/ios && xcodebuild -workspace
  Runner.xcworkspace -scheme Runner -destination 'id=<simulator-udid>' test`.
  Note the test scheme is `Runner` (the app scheme), not `RunnerTests` —
  `RunnerTests` is a target, not a scheme, in this project. Find a simulator
  UDID with `xcrun simctl list devices available`; using a `name=` destination
  can be ambiguous when multiple OS versions of the same device model are
  installed, so prefer `id=`. Run `flutter pub get`, `pod install` and create
  the stub `GoogleService-Info.plist` first (section 3); Swift Package Manager
  resolves the native iOS SDK during this build.
- The two sample builds from section 3 (`flutter build ios` in `example_spm`
  and in `example`).

**Bumping the native SDK version can break the native bridge code at compile
time**, independent of anything in this repo's own history — the native SDK
is free to add parameters to existing public APIs between releases, and
Swift/Kotlin handle that differently:
- Kotlin call sites compile fine against a newly-added parameter as long as
  the native Kotlin API declares a default value — Kotlin's `$default`
  synthetic methods let old call sites keep compiling unchanged.
- The iOS framework is a Kotlin Multiplatform module exported via Kotlin's
  Objective-C interop, and **that interop does not carry Kotlin default
  parameter values through to the generated Swift/Obj-C API** — every
  parameter becomes required from Swift, even ones that are optional-with-a-
  default on the Kotlin/Android side. So a native release can compile fine on
  Android and fail to compile on iOS for the exact same API change.

  This happened for 2.29.1: `denyAll`/`denyAllForTCF` gained a new
  `unsavedServiceDecisions` parameter (feeds the UK-DUAA "statistical
  exception" exclusion from Reject All/Deny All). Fix pattern for a wrapper
  that doesn't expose that feature in its own public API yet: pass `nil` for
  it at the bridge call site — this is exactly what the Unity/Unreal
  integrations in the core `mobile-sdk` repo do too, and is behavior-
  preserving (falls back to each service's last-persisted consent state).
  Any test fakes/mocks that subclass the native SDK to override these methods
  (see `example/ios/RunnerTests/Fake/FakeUsercentricsSDK.swift`) need their
  overridden signatures updated to match, or the override silently stops
  overriding and the fake's stubbed method just isn't called.

  **Takeaway:** after any native-SDK version bump, always do a full iOS
  `xcodebuild test` run (not just `flutter test`) before assuming the bump is
  safe — a native API addition can be a silent breaking change for the iOS
  bridge specifically, invisible from the Dart/Android side.

## 5. What CI validates vs. what's fine to skip locally

Not verified locally for the 2.29.1 release — left for CI:
- iOS device/physical-hardware testing (only ran on Simulator locally).
- Any Android instrumented/emulator tests (only the JVM unit test suite
  `:usercentrics_sdk:test` was run locally; no emulator was used).
- `pub.dev` publish dry-run / actual publish. This package is published to
  pub.dev only (there is no CocoaPods push): iOS distribution is via
  `pubspec.yaml`/pub.dev, and the native iOS SDK reaches the app through Swift
  Package Manager (the pins in `ios/usercentrics_sdk/Package.swift`).

**How the release gets published.** Creating the version tag `X.Y.Z` on
`master` (push the tag, or create the GitHub release with that tag) runs
`.github/workflows/ci.yml` for the tag. Its `release` job checks that the tag
equals the `pubspec.yaml` version (`scripts/check_release_version.dart`) and
publishes to pub.dev with `flutter pub publish -f` (OIDC, no stored token). The
`release` job only runs when **every** remaining test and build job is green:
`test-flutter`, `test-android`, `test-ios`, `build-android` and `build-ios`
(each of them needs `lint`, `format` and `pub-dry-run`). The `Build` step of
`build-ios` is non-blocking for now (`continue-on-error`, MSDK-4832), so open its
log before tagging: a red step there does not stop the release.

## 6. Commit convention

Follow the existing history (`git log --oneline`): the PR/merge title is
`Release: X.Y.Z (#NNN)`, and the branch's own commit (before merge) is
`Release: X.Y.Z` or `Bump version to X.Y.Z`. Only these should be in the
release commit/PR:
- `CHANGELOG.md`
- the version-bump files listed in section 1
- the regenerated lockfiles (`example/pubspec.lock`, `example_spm/pubspec.lock`,
  and `example/ios/Podfile.lock` if `pod install` changed it) — but see the
  churn note in section 3 about reverting *unrelated* lockfile diffs
- any code changes strictly required to keep the bump compiling/passing
  (e.g. the iOS bridge fix described in section 4) — keep these minimal and
  call them out explicitly in the PR description; they are not "unrelated
  code" if the bump doesn't build without them, but don't use the release PR
  to sneak in unrelated fixes or features.
