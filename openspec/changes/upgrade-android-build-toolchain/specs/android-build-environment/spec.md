# Spec Delta

## ADDED Requirements

### Requirement: Supported Android build toolchain versions
The repository SHALL declare the Android build toolchain as Gradle 9.3.1, Android Gradle Plugin 9.1.0 and Kotlin Gradle Plugin 2.4.0, and Android builds SHALL use those declared versions. The declared versions MUST be at or above the versions the supported Flutter release warns about, so that Android builds report no "support will soon be dropped" warnings.

#### Scenario: Building with the declared toolchain
- **WHEN** a developer or CI runs an Android build for `app`
- **THEN** the build resolves Gradle 9.3.1, AGP 9.1.0 and Kotlin 2.4.0 and completes without any toolchain version warning

#### Scenario: Toolchain drifts below the supported floor
- **WHEN** a build is configured with a Gradle, AGP or Kotlin version below the supported floor
- **THEN** the build reports the unsupported version instead of silently continuing

### Requirement: Legacy AGP DSL and Kotlin plugin opt-outs
The repository SHALL keep the legacy Android Gradle DSL and the Kotlin Gradle Plugin enabled (`android.newDsl=false` and `android.builtInKotlin=false`) for as long as the Flutter Gradle Plugin does not support the new AGP DSL or any Android plugin in the app still applies the Kotlin Gradle Plugin. Built-in Kotlin MUST NOT be enabled until every Android plugin in the app has migrated off the Kotlin Gradle Plugin.

#### Scenario: Building with unmigrated plugins
- **WHEN** an Android build runs while at least one plugin still applies the Kotlin Gradle Plugin
- **THEN** the build succeeds using the legacy Kotlin Gradle Plugin and legacy DSL opt-outs

#### Scenario: Attempting to enable built-in Kotlin early
- **WHEN** a change enables built-in Kotlin while plugins still apply the Kotlin Gradle Plugin
- **THEN** the change is treated as out of scope for the toolchain upgrade and is not merged as part of it

### Requirement: Supported Kotlin compiler options configuration
Android modules SHALL configure Kotlin compilation through the supported compiler options DSL and MUST NOT use the deprecated `kotlinOptions` DSL, which is an error from Kotlin 2.2 onward.

#### Scenario: Compiling an Android module
- **WHEN** an Android module is configured and compiled with the declared Kotlin version
- **THEN** its Kotlin compilation settings are applied without deprecated DSL errors and the module compiles with the declared JVM target

### Requirement: Release shrinking compatibility
Android release builds SHALL produce a runnable application under the declared Android Gradle Plugin, including its stricter handling of R8 keep rules. Keep rules that relied on implicit default-constructor retention MUST either be made explicit or the stricter behavior MUST be pinned off in the build configuration.

#### Scenario: Release build after the toolchain upgrade
- **WHEN** a release Android build is produced with the declared toolchain
- **THEN** the build succeeds and the resulting application starts without missing-class or missing-constructor failures

#### Scenario: Reusing the Gradle cache after a release build with PayU
- **WHEN** a release app bundle and release APK are built using the same Gradle cache
- **THEN** both builds succeed and R8 produces the standard release mapping file without writing a PayU mapping file into a cached dependency transform
- **AND** the release shrinker applies the PayU consumer rules that remain after filtering out their mapping directives

### Requirement: CI toolchain compatibility
Android CI jobs SHALL build with the declared toolchain using their pinned Flutter version. If the pinned Flutter version cannot build the declared toolchain, the pinned Flutter version MUST be aligned before the toolchain change is merged.

#### Scenario: CI Android build
- **WHEN** an Android CI job runs with the declared toolchain
- **THEN** the job completes successfully with its pinned Flutter version

#### Scenario: Pinned Flutter cannot build the toolchain
- **WHEN** the Flutter version pinned in CI cannot build the declared toolchain
- **THEN** the toolchain change is not merged until the pinned Flutter version is aligned or the toolchain is lowered to a version the pinned Flutter supports

### Requirement: Plugin module compile SDK compatibility
Every Android plugin module in the app build SHALL compile against a compile SDK that is at or above the minimum compile SDK declared by each of its dependencies. The Android build MUST NOT disable that check project-wide to hide a module that is below its dependencies' minimum.

#### Scenario: Plugin module below its dependencies' minimum
- **WHEN** an Android build runs with a plugin module whose compile SDK is below a dependency's declared minimum compile SDK
- **THEN** the build fails and reports the module and the required compile SDK

#### Scenario: Plugin module raised to a compatible compile SDK
- **WHEN** a plugin module compiles against a compile SDK at or above every dependency's declared minimum
- **THEN** the module's AAR metadata check passes and the build continues
