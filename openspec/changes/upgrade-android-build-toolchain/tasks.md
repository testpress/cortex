# Tasks

## 1. Toolchain version bumps

- [x] 1.1 Set `distributionUrl` in `app/android/gradle/wrapper/gradle-wrapper.properties` to `gradle-9.3.1-all.zip`; verify `cd app/android && ./gradlew --version` reports Gradle 9.3.1.
- [x] 1.2 Bump `com.android.application` to `9.1.0` in the `plugins {}` block of `app/android/settings.gradle.kts`; verify `./gradlew help` resolves AGP 9.1.0 without error.
- [x] 1.3 Bump `org.jetbrains.kotlin.android` to `2.4.0` in the same `plugins {}` block; verify `./gradlew help` still succeeds and `flutter build apk --debug` prints no "support will soon be dropped" warning for Gradle, AGP or Kotlin.

## 2. Kotlin compiler options migration

- [x] 2.1 Replace `android { kotlinOptions { jvmTarget = ... } }` in `app/android/app/build.gradle.kts` with a top-level `kotlin { compilerOptions { jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17 } }` block; verify the app module configures with no `kotlinOptions` deprecation error and keeps JVM target 17.
- [x] 2.2 Add comments in `app/android/gradle.properties` explaining that `android.newDsl=false` and `android.builtInKotlin=false` are retained because the Flutter Gradle Plugin does not support the new AGP DSL and 14 Android plugins still apply the Kotlin Gradle Plugin; verify both flags are still `false` and the comments are present.

## 3. AGP 9 and Gradle 9 build verification

- [x] 3.1 Run `flutter build apk --debug` from `app` and fix any Gradle 9 or AGP 9 rejections in `app/android/build.gradle.kts`, `app/android/app/build.gradle.kts`, or plugin build scripts surfaced by the build; verify the debug APK is produced.
- [x] 3.2 Review `app/android/app/proguard-rules.pro` for keep rules that rely on implicit default-constructor retention and either make them explicit or pin `android.r8.strictFullModeForKeepRules=false` in `app/android/gradle.properties` with a comment; verify `flutter build appbundle --release` succeeds.
- [ ] 3.3 Audit the remaining AGP 9 default flips (`android.uniquePackageNames`, `android.enableAppCompileTimeRClass`, `android.defaults.buildfeatures.resvalues`, `android.sdk.defaultTargetSdkToCompileSdkIfUnset`) against the release build and pin any flag that regresses behavior, with a comment explaining why; verify the release build still succeeds.
- [ ] 3.4 Install the release build on a device and smoke-test app start, Sentry initialization, sign-in and deep-link routing; verify there are no missing-class or missing-constructor failures.
- [x] 3.5 Filter PayU's consumer mapping directives and rebuild the app bundle and APK using the same Gradle cache. Verify that R8 still emits its standard mapping file and that the cache has no new PayU mapping file.

## 4. Consistency and documentation

- [x] 4.1 Align the `buildscript` versions in `packages/zoom/android/build.gradle.kts` to AGP 9.1.0 and Kotlin 2.4.0; verify the file matches the app versions and that `app/pubspec.lock` and the app build are unchanged.
- [x] 4.2 Update the stale Gradle version comment in `.github/workflows/android-release.yml` and confirm the wrapper cache key still hashes `app/android/gradle/wrapper/gradle-wrapper.properties`; verify the workflow YAML is valid.

## 5. CI integration check

- [ ] 5.1 Run the Android CI jobs (`.github/workflows/test.yaml` build job and `.github/workflows/android-release.yml`) on the branch with the pinned Flutter 3.44.4; verify they pass, or if they fail, stop and apply the design's Decision 5 fallback (follow-up change against `github-actions-ci`, or lower the toolchain to Gradle 9.1.0 / AGP 9.0.1 / Kotlin 2.3.20) and record the outcome in this change.
- [x] 5.2 Run `openspec validate "upgrade-android-build-toolchain" --strict`; verify it reports the change as valid.

## 6. Plugin compile SDK compatibility

- [x] 6.1 Bump `image_cropper` to `^12.2.1` in `packages/core/pubspec.yaml` and regenerate `app/pubspec.lock`; verify `flutter pub get` resolves image_cropper 12.2.1 with `image_cropper_platform_interface` 8.x in both `app` and `packages/core`, and `flutter analyze` in `packages/core` passes.
- [x] 6.2 Raise `compileSdk` to 36 for the plugin modules that hardcode an older value, from `app/android/build.gradle.kts`; verify the CI debug APK build passes `:payu_checkoutpro_flutter:checkDebugAarMetadata` and `:tpstreams_player_sdk:checkDebugAarMetadata`.
- [x] 6.3 Confirm no other plugin module hardcodes a `compileSdk` below 34; verify by scanning the plugin build files listed in `app/.flutter-plugins-dependencies` and by a green CI debug APK build.

## Notes

- Applied on 2026-12-04: 1.1, 1.2, 1.3, 2.1, 2.2, 4.1, 4.2 and 5.2 edits are in place. Only 1.1, 2.2, 4.1, 4.2 and 5.2 could be verified here.
- 1.1 verified: `./gradlew --version` in `app/android` reports Gradle 9.3.1 on launcher JVM 21.
- Blocked in the applying environment: the JVM has no outbound network (curl works, `java` connect times out), and AGP 9.1.0 / Kotlin 2.4.0 are not in the local Gradle cache, so `./gradlew help` and the Flutter builds cannot run. `./gradlew help --offline` fails while configuring Flutter's own `flutter_tools/gradle` composite build (`org.gradle.kotlin.kotlin-dsl:6.4.2` not cached) — unrelated to this change.
- Remaining work needs a machine with network: verify 1.2, 1.3 and 2.1 with `./gradlew help` and `flutter build apk --debug`, then 3.1–3.4, then 5.1.
- 2026-12-04 (second pass): the CI debug APK build failed at `:image_cropper:checkDebugAarMetadata` because AGP 9 enforces `minCompileSdk` from dependency AAR metadata. Group 6 adds `image_cropper` 9.1.0 → 12.2.1 (its Android module compiles against API 36) and a targeted `compileSdk` override for `payu_checkoutpro_flutter`, whose latest published version (1.5.0) still hardcodes `compileSdkVersion 31`.
- The lock was regenerated in a scratch worktree; the main working tree was on `main` with another session's uncommitted changes and was left untouched.
- 2026-12-04 (third pass): the first version of the payu override did not compile. Gradle's Kotlin DSL compiles `Action<T> { … }` SAM-with-receiver, so the explicit `subproject ->` parameter made the lambda a `Function2` and `app/android/build.gradle.kts` failed script compilation (`Unresolved reference 'name' / 'afterEvaluate' / 'extensions'`). Replaced with an explicit `object : org.gradle.api.Action<Project>` whose `execute(subproject: Project)` parameter is typed, so no SAM-with-receiver inference is involved.
- CI on 54765f40: format, analyze ("Analyzing cortex... No issues found") and test all passed; only `build` failed, at script compilation.
- 2026-12-04 (fourth pass): CI on 61f84260 got past script compilation and past `:image_cropper:checkDebugAarMetadata` (so the 12.2.1 upgrade works) and past `:payu_checkoutpro_flutter:checkDebugAarMetadata` (so the `afterEvaluate` override is accepted by AGP 9.1.0). It then failed at `:tpstreams_player_sdk:checkDebugAarMetadata`: that module hardcodes `compileSdkVersion 34` while its `androidx.media3:*:1.8.1` dependencies require 35. The first scan used a `< 34` threshold and missed it, so the override now covers all twelve plugin modules that hardcode a `compileSdk` below the app's 36 (`jni` excluded on purpose, `image_cropper` fixed by its upgrade).
- 2026-12-04 (fifth pass): CI on 707b2a81 passed every AAR metadata check (including `:tpstreams_player_sdk`) and failed at `:app:compileDebugJavaWithJavac` with `cannot find symbol: class FilePickerPlugin`. Cause: `file_picker` 11.x applies KGP only below AGP 9 and expects built-in Kotlin above it, while this app keeps `android.builtInKotlin=false`; Flutter's `detectApplyingKotlinGradlePlugin` skips it because its textual detection sees the plugin's conditional `apply plugin: 'org.jetbrains.kotlin.android'` line. Fix: apply `kotlin-android` to the `file_picker` subproject from the root build script and put KGP 2.4.0 on its buildscript classpath. It is the only plugin in the set with that combination.
- 2026-12-04 (sixth pass): CI on 5aea7823 compiled file_picker's Kotlin for the first time (`:file_picker:compileDebugKotlin` now runs) and failed on `Inconsistent JVM-target compatibility detected for tasks 'compileDebugJavaWithJavac' (17) and 'compileDebugKotlin' (21)`. The plugin skips its `kotlinOptions { jvmTarget = 17 }` on AGP 9 as well, so Kotlin defaults to the Gradle JVM. The module's Java target is now raised to 21 in `afterEvaluate` to match. Rejected alternatives: `com.android.built-in-kotlin` (AGP 9.1.0 ships no such plugin id — verified in the jar's `META-INF/gradle-plugins/`), `LibraryExtension.enableKotlin` (unverifiable whether it overrides the global opt-out here), and setting Kotlin's `jvmTarget` from the root script (needs KGP types).
- 2026-12-04 (green): CI run 47285410053 on cbbdb917 is green — format, analyze, test and build all pass, and the build produced `build/app/outputs/flutter-apk/app-debug.apk`. The build log contains no "support will soon be dropped" warning for Gradle, AGP or Kotlin, which closes 1.2, 1.3 and 2.1 as well as 3.1, 6.2 and 6.3. Flutter still prints the expected warning that eight plugins apply KGP, because this change keeps `android.builtInKotlin=false`.
- 5.1 is only partly verifiable from a PR: `test.yaml` (format/analyze/test/build) passes on the pinned Flutter 3.44.4, but `android-release.yml` is `workflow_call` only — it is invoked by `deploy.yml` through `workflow_dispatch`, which also deploys to Google Play, so it cannot be exercised from this branch.
- 2026-12-04: the app's own ProGuard rules contain no rules that rely on implicit default-constructor retention. PayU's consumer rules did cause R8 to write `out.map` into a Gradle transform and break the next release build. After filtering 12 `-printmapping` directives across 11 PayU AARs, both the release app bundle and APK built in sequence with Flutter 3.47.5 and Java 21 using the same Gradle cache. R8 produced its standard `mapping.txt` and the transform cache contained no `out.map`. The resulting APK installed and cold-started on an I2405. Sign-in, Sentry, deep-link routing, and PayU checkout still need an authenticated smoke test.
