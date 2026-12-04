# Proposal

## Why

Flutter 3.47.5 warns that support for the app's Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20 "will soon be dropped", and those three versions sit exactly on Flutter's current *error* floors — the next Flutter release turns the warnings into build failures. Bumping to the versions Flutter 3.47 verifies keeps Android builds working and clears the warnings.

## What Changes

- Bump the Gradle wrapper in `app/android/gradle/wrapper/gradle-wrapper.properties` from 8.14 to 9.3.1.
- Bump `com.android.application` from 8.11.1 to 9.1.0 and `org.jetbrains.kotlin.android` from 2.2.20 to 2.4.0 in `app/android/settings.gradle.kts`.
- Migrate `app/android/app/build.gradle.kts` from the deprecated `android { kotlinOptions { jvmTarget } }` DSL to a top-level `kotlin { compilerOptions { jvmTarget } }` block, because `kotlinOptions` properties are deprecation-error level from Kotlin 2.2 onward.
- Keep `android.newDsl=false` and `android.builtInKotlin=false` in `app/android/gradle.properties` and document why: the Flutter Gradle Plugin does not support the new AGP DSL yet, and 14 of the app's 31 Android plugins still apply the Kotlin Gradle Plugin.
- Review `app/android/app/proguard-rules.pro` against AGP 9's `android.r8.strictFullModeForKeepRules=true` default and pin the property back if release shrinking regresses.
- Verify that the Flutter version pinned in CI (3.44.4) builds with the new toolchain; if it does not, record the fallback (align CI Flutter, or drop to the Flutter 3.44 template set of Gradle 9.1.0 / AGP 9.0.1 / Kotlin 2.3.20).

Non-goals: enabling built-in Kotlin or the new AGP DSL, migrating or upgrading plugins that apply KGP, and changing the CI Flutter pin.

## Capabilities

### New Capabilities

### Modified Capabilities
- `android-build-environment`: declare the supported Gradle, AGP and Kotlin versions for Android builds, and declare that the legacy AGP DSL and Kotlin Gradle Plugin opt-outs stay enabled until plugins migrate.

## Impact

- `app/android/gradle/wrapper/gradle-wrapper.properties` (Gradle 8.14 → 9.3.1)
- `app/android/settings.gradle.kts` (AGP 8.11.1 → 9.1.0, Kotlin 2.2.20 → 2.4.0)
- `app/android/app/build.gradle.kts` (`kotlinOptions` → `kotlin.compilerOptions`)
- `app/android/gradle.properties` (retain and document `android.newDsl=false`, `android.builtInKotlin=false`)
- `app/android/app/proguard-rules.pro` (R8 strict full mode review)
- `packages/zoom/android/build.gradle.kts` (already pins AGP 9.0.1 / Kotlin 2.3.20 in its own buildscript; align for consistency — it is not part of the app build today)
- `.github/workflows/*.yaml` (verification only; no version changes in this change)
- No Dart source changes; no plugin dependency upgrades.
