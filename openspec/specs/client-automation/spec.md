# client-automation Specification

## Purpose
TBD - created by archiving change dynamic-client-branding. Update Purpose after archive.
## Requirements
### Requirement: Centralized Client Automation Utilities
The system SHALL provide a centralized Dart library (`client_utils.dart`) that handles API requests, JSON parsing, file downloading, and Git restoration.

#### Scenario: Fetching remote client configuration
- **WHEN** the automation script executes
- **THEN** it fetches the remote config from the specified API_BASE_URL and parses the `InstituteSettings`

#### Scenario: Restoring workspace state
- **WHEN** the script completes or encounters an error
- **THEN** it executes `git checkout .` to discard native target modifications

### Requirement: Interactive Client Runner
The system SHALL provide an interactive `run_client.dart` wrapper script to execute `flutter run` with injected client assets.

#### Scenario: Running the app
- **WHEN** a developer executes `dart app/scripts/run_client.dart --url=<base_url>`
- **THEN** the script downloads the remote logo, injects it into local assets, and launches the app using `flutter run`

### Requirement: Client APK Generator
The system SHALL provide a `generate_client_app.dart` script to automate production APK builds, signing the APK with the client's release keystore when available and falling back to debug signing otherwise.

#### Scenario: Building the APK with a configured release keystore
- **WHEN** a developer or CI executes `dart run app/scripts/generate_client_app.dart` for a client whose remote config includes `keystore_file`
- **THEN** the script downloads `keystore.jks`, injects `android.injected.signing.*` properties into `app/android/gradle.properties`, invokes `flutter build apk`, and removes the temporary `keystore.jks` during cleanup

#### Scenario: Building the APK without a configured release keystore
- **WHEN** a developer or CI executes `dart run app/scripts/generate_client_app.dart` for a client without `keystore_file`
- **THEN** the script skips release signing injection, invokes `flutter build apk` using the default debug signing config, and completes without error

### Requirement: Shared Android Release Signing Setup
The centralized client automation utilities (`client_utils.dart`) SHALL provide a shared helper to download the client's Android keystore and inject signing properties into `app/android/gradle.properties`.

#### Scenario: Reusing shared signing helper across release and APK scripts
- **WHEN** `prepare_release.dart` or `generate_client_app.dart` configures Android release signing for a client with `keystoreUrl`
- **THEN** both scripts invoke the same helper in `client_utils.dart` to download `app/android/app/keystore.jks` and append `android.injected.signing.*` properties to `app/android/gradle.properties`

### Requirement: Workflow Asset Links Config Output
The `Generate Android APK` GitHub Actions workflow (`generate_client_app.yaml`) SHALL extract the built APK's package name and SHA-256 certificate fingerprint and print the corresponding `assetlinks.json` JSON snippet.

#### Scenario: Printing deep link config after APK build
- **WHEN** the `Generate Android APK` workflow finishes building the `.apk`
- **THEN** it extracts the APK's `package_name` and uppercase colon-separated `sha256_cert_fingerprints` and outputs the `assetlinks.json` JSON array to the workflow logs and GitHub Step Summary

### Requirement: Opaque iOS Native Launcher Icon Generation
The centralized client automation utilities (`client_utils.dart`) SHALL always configure `flutter_launcher_icons` with `remove_alpha_ios: true` when generating iOS launcher icons so Apple App Store Connect / TestFlight never receives a 1024×1024 icon with an alpha channel, regardless of date or seasonal flags.

#### Scenario: Generating iOS launcher icon config outside Christmas season
- **WHEN** `generateNativeIcons` prepares `flutter_launcher_icons.yaml` for `platform: 'ios'` (with `christmas: false` or `christmas: true`)
- **THEN** the generated config SHALL set `ios: true`, `android: false`, and `remove_alpha_ios: true`

#### Scenario: Generating Android launcher icon config remains unchanged
- **WHEN** `generateNativeIcons` prepares `flutter_launcher_icons.yaml` for `platform: 'android'`
- **THEN** the generated config SHALL set `android: true`, `ios: false`, and `remove_alpha_ios: false`

