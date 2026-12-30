## ADDED Requirements

### Requirement: Opaque iOS Native Launcher Icon Generation
The centralized client automation utilities (`client_utils.dart`) SHALL always configure `flutter_launcher_icons` with `remove_alpha_ios: true` when generating iOS launcher icons so Apple App Store Connect / TestFlight never receives a 1024×1024 icon with an alpha channel, regardless of date or seasonal flags.

#### Scenario: Generating iOS launcher icon config outside Christmas season
- **WHEN** `generateNativeIcons` prepares `flutter_launcher_icons.yaml` for `platform: 'ios'` (with `christmas: false` or `christmas: true`)
- **THEN** the generated config SHALL set `ios: true`, `android: false`, and `remove_alpha_ios: true`

#### Scenario: Generating Android launcher icon config remains unchanged
- **WHEN** `generateNativeIcons` prepares `flutter_launcher_icons.yaml` for `platform: 'android'`
- **THEN** the generated config SHALL set `android: true`, `ios: false`, and `remove_alpha_ios: false`
