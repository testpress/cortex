## Why

Scanning an institute QR code or opening an institute web link fell back to the browser instead of opening the mobile app. Verified App Links/Universal Links must work for every white-label institute from one shared codebase without hardcoding institute domains or credentials in tracked app code.

Android App Links were tied to dynamically injected manifest hosts, iOS had no Associated Domains entitlement or verification artifact workflow, and absolute platform URLs were passed into `?redirect=` as full URLs, which the login redirect sanitizer rejected because only relative in-app paths are allowed.

## What Changes

- Drive Android `autoVerify` HTTPS App Links strictly from manifest placeholders (`deepLinkHost`, `whiteLabeledHost`) with no institute-specific host in `AndroidManifest.xml`.
- Generate per-institute iOS Associated Domains entitlements (`applinks:<host>`) at release/run time from client config, keeping the tracked `Runner.entitlements` empty and shared. Keep `FlutterDeepLinkingEnabled` enabled in shared `Info.plist`.
- Inject `DEEP_LINK_HOST` and `WHITE_LABELED_HOST` as Flutter compile-time defines from the existing client configuration and resolve internal hosts dynamically from `InstituteSettings.domainUrl`, build defines, and the platform domain; remove hardcoded tenant domains.
- Normalize absolute platform URLs to relative auth redirect targets and keep route aliases for web paths.
- Move verification artifacts out of shared app web assets into parameterized deployment templates/guidance in `docs/app-links.md`.
- Update tests to cover multi-institute host resolution, spoofed-domain rejection, route mapping, and auth redirect preservation without institute-specific literals.

## Capabilities

### Modified Capabilities
- `deep-link-resolution`: Resolves hosts dynamically from tenant/build configuration, rejects spoofed hosts, and preserves relative auth redirect targets across white-label builds.

## Impact

- `packages/core/lib/data/config/app_config.dart`
- `packages/testpress/lib/navigation/deep_link_handler.dart`
- `packages/testpress/lib/navigation/routes/deep_link_routes.dart`
- `packages/testpress/lib/navigation/routes/auth_routes.dart`
- `packages/testpress/lib/navigation/url_dispatcher.dart`
- `app/android/app/src/main/AndroidManifest.xml`
- `app/ios/Runner/Info.plist`, `app/ios/Runner/Runner.entitlements`, `app/ios/Runner.xcodeproj/project.pbxproj`
- `app/scripts/client_utils.dart`, `app/scripts/prepare_release.dart`
- `docs/app-links.md`
- Navigation tests under `packages/testpress/test/navigation/` and `packages/core/test/`
