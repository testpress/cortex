# Design

## Context

`app/android` uses the Kotlin DSL. Versions live in two places: `gradle/wrapper/gradle-wrapper.properties` (Gradle 8.14) and the `plugins {}` block of `settings.gradle.kts` (AGP 8.11.1, Kotlin 2.2.20). The app module applies `kotlin-android` and configures Kotlin through `android { kotlinOptions { jvmTarget } }`. `gradle.properties` carries `android.newDsl=false` and `android.builtInKotlin=false` (added by the Flutter migrator), performance settings, and a note that the configuration cache is disabled because of the Flutter Gradle Plugin.

Toolchain floors, from the two Flutter versions in play:

| | Gradle | AGP | Kotlin |
|---|---|---|---|
| Current app | 8.14 | 8.11.1 | 2.2.20 |
| Flutter 3.47.5 error floor | 8.14.0 | 8.11.1 | 2.2.20 |
| Flutter 3.47.5 warn floor | 9.1.0 | 9.0.1 | 2.3.20 |
| Flutter 3.47.5 template | 9.3.1 | 9.1.0 | 2.4.0 |
| Flutter 3.44.4 (CI pin) template | 9.1.0 | 9.0.1 | 2.3.20 |

The app sits exactly on the 3.47.5 error floors. CI pins Flutter 3.44.4, whose floors are lower and which enforces no upper bound. AGP 9 requires JDK 17+; the repo already declares Java 21 (`.java-version`, launcher validation) and Flutter is configured to JBR 21, so the JDK is not part of this change.

The app resolves 31 Android plugins. Fourteen of them reference the Kotlin Gradle Plugin in their Android build scripts and eight use `kotlinOptions`; all currently come from pub.dev. `packages/zoom` pins AGP 9.0.1 / Kotlin 2.3.20 in its own `buildscript` block but is not in `app/pubspec.lock`, so it does not participate in the app build.

AGP 9.0 also changed behavior: it now enforces the `minCompileSdk` declared in dependency AAR metadata, so a plugin module whose `compileSdk` is lower fails `checkDebugAarMetadata`. Two of the 31 plugin modules hardcode a `compileSdk` below 34: `image_cropper` 9.1.0 (33) and `payu_checkoutpro_flutter` 1.4.5 (31). AGP 9.0 also flipped `android.dependency.useConstraints` from `true` to `false`, which is the likely reason `image_cropper` now resolves AndroidX versions that require API 34.

## Goals / Non-Goals

**Goals:**
- One coherent version set that clears the warn floors of Flutter 3.47.5 and stays inside JetBrains' fully-supported KGP matrix.
- No Dart source changes and no plugin dependency upgrades.
- Keep the legacy AGP DSL and Kotlin Gradle Plugin path working for unmigrated plugins.
- Verified by a debug build, a release build, and a CI Android build.

**Non-Goals:**
- Enabling built-in Kotlin or the new AGP DSL.
- Migrating or upgrading plugins that apply the Kotlin Gradle Plugin.
- Changing the Flutter version pinned in CI workflows.
- Enabling the Gradle configuration cache, or changing `minSdk` / `targetSdk` / `compileSdk`.

## Decisions

**1. Target Gradle 9.3.1 + AGP 9.1.0 + Kotlin 2.4.0.**
This is the Flutter 3.47.5 template set, and KGP 2.4.x is fully supported against Gradle up to 9.5.0 and AGP up to 9.1.0, so the trio is inside the tested matrix. AGP 9.1 requires Gradle 9.3.1, which is why Gradle cannot stop at the 9.1.0 warn floor.
*Alternative:* the warn-floor minimum (9.1.0 / 9.0.1 / 2.3.20). Smaller diff, but it lands one release behind the template immediately and pairs AGP 9.0.1 with its own minimum Gradle.

**2. Keep `android.newDsl=false`, `android.builtInKotlin=false`, and `id("kotlin-android")` in the app module.**
The Flutter Gradle Plugin does not support the new AGP DSL yet (flutter/flutter#180137), and 14 plugins still apply KGP. Flutter supports AGP 9 with these opt-outs, and the 3.47 template ships them.
*Alternative:* enable built-in Kotlin. Requires every plugin migrated first; deferred to a separate change.

**3. Migrate `android { kotlinOptions { jvmTarget } }` to a top-level `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`.**
`kotlinOptions` properties are deprecation-error level from Kotlin 2.2. Kotlin DSL accessors currently mask that as a warning, but Groovy plugin scripts hard-fail, so the app should not rely on the deprecated form. This matches the Flutter 3.47 template.

**4. Bump the wrapper by editing `distributionUrl` only.**
The existing wrapper jar bootstraps 9.3.1 without regeneration, which keeps the diff to one line. The CI wrapper cache key hashes this file, so the cache busts on its own; only the stale comment in `android-release.yml` needs updating.

**5. Do not change the CI Flutter pin in this change; verify it instead.**
If Flutter 3.44.4 cannot build AGP 9.1.0, the fallback order is: (a) align the CI Flutter pin in a follow-up change against `github-actions-ci` (whose spec still pins 3.41.1 and is already stale against the workflows' 3.44.4), or (b) drop the toolchain to the Flutter 3.44 template set (9.1.0 / 9.0.1 / 2.3.20), which still clears every 3.47.5 warn floor. Note that (b) does not avoid the `minCompileSdk` enforcement introduced in AGP 9.0, so it only helps when the failure is unrelated to plugin compile SDKs.

**6. Handle R8 strict keep rules by making rules explicit, pinning the flag off only as a last resort.**
AGP 9 defaults `android.r8.strictFullModeForKeepRules=true`, so `-keep class X` no longer retains the default constructor. Prefer expanding the rules in `app/android/app/proguard-rules.pro`; pin the property back in `gradle.properties` only if a release build regresses and the rule set cannot be fixed quickly.

**7. Align `packages/zoom/android/build.gradle.kts` to the same versions.**
It is outside the app build today, so this is consistency only and must not change app behavior.

**8. Upgrade `image_cropper` to 12.2.1, not 13.x or 14.x.**
12.2.1 compiles its Android module against API 36, and its `image_cropper_platform_interface` 8.0.0 exposes the same fields as the resolved 7.2.0, so `AppImageCropper` needs no changes. 13.0.0 and 14.0.0 are AGP 9-native (property-style DSL, no `lintOptions`) but require Flutter `>=3.47.0` while CI pins 3.44.4, so adopting them would force the `github-actions-ci` change this change defers.
*Alternative:* 13.0.0 plus a CI Flutter bump — better long-term, larger blast radius (14.0.0 also needs Dart `^3.11.0` and adds an iOS SPM dependency).

**9. Raise the `compileSdk` of plugin modules that hardcode an old value, from the app's root build script.**
AGP 9.1.0 accepts a `compileSdkVersion` call made in `afterEvaluate` (confirmed: configuration completes and the affected module's AAR metadata check passes), so a named map in `app/android/build.gradle.kts` is enough. Twelve plugin modules hardcode a `compileSdk` below the app's 36 and are raised to 36; `image_cropper` is not among them because upgrading to 12.2.1 fixed it, and `jni` is left alone because it pins 35 deliberately. Two of the twelve (`payu_checkoutpro_flutter`, `tpstreams_player_sdk`) were the ones that actually failed; the rest are raised to stop the same failure appearing one CI run at a time.
*Alternatives:* upgrading each plugin until none hardcodes an old value (no published `payu_checkoutpro_flutter` version moves off 31, and `tpstreams_player_sdk` 2.2.43 still ships the same module), or `android.experimental.disableCompileSdkChecks=true` project-wide — one line, but it disables the check everywhere and is an experimental flag.

**10. Apply the Kotlin Gradle Plugin to `file_picker` from the app's root build script.**
`file_picker` 11.x applies KGP only when it detects AGP < 9 and otherwise expects AGP's built-in Kotlin. This app keeps `android.builtInKotlin=false`, and Flutter's own fallback (`detectApplyingKotlinGradlePlugin`) decides whether a plugin applies KGP by matching its build script text — it sees `file_picker`'s conditional `apply plugin: 'org.jetbrains.kotlin.android'` line, assumes the plugin handles it, and skips it. Nothing compiles the module's Kotlin sources, so `FilePickerPlugin` is missing when `:app:compileDebugJavaWithJavac` runs. Applying `kotlin-android` to that one subproject, and putting KGP 2.4.0 on its buildscript classpath so its own `1.8.22` entry does not win, is the smallest fix that keeps the legacy KGP path this change chose.
*Alternatives:* enabling built-in Kotlin for just that module — AGP 9.1.0 ships no `com.android.built-in-kotlin` plugin id (checked in `META-INF/gradle-plugins/` of the 9.1.0 jar), and whether `LibraryExtension.enableKotlin` overrides the global `android.builtInKotlin=false` cannot be verified here; upgrading `file_picker` to 13.x (a full restructure — Android moved to a separate `android_file_picker` package and `pickFiles()` now returns `List<PlatformFile>`, so the Dart call sites in `packages/core` and `packages/discussions` would have to change); or enabling built-in Kotlin globally, which is blocked because seven plugins still apply KGP and `payu_checkoutpro_flutter` has no version that does not.
*JVM target:* with KGP applied, `file_picker` also skips its `kotlinOptions { jvmTarget = 17 }` block on AGP 9, so Kotlin defaults to the Gradle JVM (21 on CI) while its Java still compiles at 17 and KGP fails the JVM-target consistency check. The module's Java target is raised to 21 to match. The alternative, setting Kotlin's `jvmTarget` from the root script, needs KGP types the root script cannot reference reliably.
*Consequence:* this is the second plugin assumption about AGP 9 that the legacy opt-out breaks (the first was `minCompileSdk`). Migrating to built-in Kotlin is where Flutter is heading, and it belongs in a follow-up change once the KGP-applying plugins have compatible versions.

**11. Generate release shrinker rules for the affected PayU dependencies.**
PayU AARs supply `-printmapping` directives in their consumer rules. R8 writes the resulting mapping into the dependency's transformed directory, and a later build fails when Gradle detects that the cached directory changed. Use AGP's release `ignoreFrom` filter for the affected coordinates and generate replacement rules from the AARs on the release runtime classpath. Remove each `-printmapping` directive and keep the remaining rules from the resolved versions. Register the generated file as a variant ProGuard input so R8 runs after generation and continues to produce the Android Gradle Plugin's standard mapping file.

## Risks / Trade-offs

- [CI's pinned Flutter 3.44.4 may not build AGP 9.1.0] → verify with a CI Android build before merge; apply fallback (a) or (b) from Decision 5.
- [A plugin's Groovy build script may hard-fail on `kotlinOptions` under KGP 2.4.0] → surface it in the debug build; upgrade that plugin, since KGP cannot be lowered below the warn floor.
- [AGP 9 default flips beyond Kotlin: `uniquePackageNames`, `enableAppCompileTimeRClass`, `defaults.buildfeatures.resvalues=false`, `sdk.defaultTargetSdkToCompileSdkIfUnset`] → verify debug and release builds; pin individual flags back in `gradle.properties` and document each if a regression appears.
- [Release shrinking output changes] → smoke-test a release APK/AAB on a device (app start, Sentry, sign-in, deep links).
- [Gradle 9 removals in `app/android/build.gradle.kts` (`subprojects`, `evaluationDependsOn`, `JavaCompile` source compatibility)] → verify with `./gradlew help` plus a full build; adjust only if Gradle rejects something.
- [Two Flutter versions in play] → the trio satisfies both floors, but local verification only covers 3.47.5; CI is the check for 3.44.4.
- [AGP 9 may reject a `compileSdk` change applied in `afterEvaluate`] → CI on `61f84260` reached task execution and `payu_checkoutpro_flutter` stopped failing, so the mechanism works at this AGP version; if a future AGP rejects it, move the override to `androidComponents.finalizeDsl`, or as a last resort set `android.experimental.disableCompileSdkChecks=true`.
- [Raising `compileSdk` for modules that do not need it could surface a plugin source error against API 36] → the override only sets the compile SDK, not source or target compatibility; if a module fails to compile, drop its entry and upgrade that plugin instead.
- [PayU's or tpstreams' SDK AARs may later require a compile SDK above 36] → raise the override value together with the app's `compileSdk`.
- [`app/pubspec.lock` now carries incidental transitive bumps (`intl`, `matcher`, `meta`, `test_api`, `vector_math`)] → any `flutter pub get` on the current constraints produces them; review them as part of the lock diff rather than treating them as plugin upgrades.

## Migration Plan

1. One commit: three version bumps, the `kotlinOptions` → `kotlin.compilerOptions` migration, and comment fixes.
2. Verify locally in order: `flutter build apk --debug`, then a release build, then install and start the app.
3. Merge once the CI Android build passes.

Rollback is a revert of that single commit; there is no dependency or generated state to unwind, and Gradle caches are keyed by version.

## Open Questions

- Whether the CI-pinned Flutter 3.44.4 builds AGP 9.1.0. The verification task answers it; if the answer is no, the follow-up is a separate change against `github-actions-ci`.
