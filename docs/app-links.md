# Multi-Institute App Links and Universal Links

App Links (Android) and Universal Links (iOS) are configured dynamically per institute build. No institute-specific domains or signing credentials are stored in shared app code.

## Build-Time Domain Injection

Client configuration (`app/scripts/client_utils.dart`) resolves two hosts from the active institute's remote config:

- `deepLinkHost`: the host of the build's `API_BASE_URL`.
- `whiteLabeledHost`: the host parsed from `white_labeled_host_url`, falling back to `deepLinkHost`.

These hosts are injected into:

- Android `manifestPlaceholders` (`deepLinkHost`, `whiteLabeledHost`) via `android/gradle.properties`, used by the verified HTTPS `autoVerify="true"` intent filter.
- Flutter compile-time defines (`DEEP_LINK_HOST`, `WHITE_LABELED_HOST`) so `DeepLinkHandler` recognizes the active tenant domain during cold start and navigation.
- iOS `Runner/Runner.entitlements` (`com.apple.developer.associated-domains`) through `updateIosDeepLinkConfig`, called by `prepare_release.dart` and `run_client.dart`/client generation workflows.

`app/ios/Runner/Runner.entitlements` is intentionally empty in tracked source. Each release/client build injects the applicable `applinks:<host>` entries for that institute.

## Android App Links Verification

For each institute domain, generate and host `https://<institute-domain>/.well-known/assetlinks.json`:

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "<ANDROID_APPLICATION_ID>",
      "sha256_cert_fingerprints": [
        "<RELEASE_CERT_SHA256_FINGERPRINT>"
      ]
    }
  }
]
```

Steps:

1. Build the signed APK/AAB for the institute. The `Generate Android APK` workflow prints a ready-to-copy `assetlinks.json` snippet for the generated APK, including package name and release certificate SHA-256.
2. Fill in the institute's Android application ID and release certificate SHA-256 fingerprint.
3. Serve the file at `https://<institute-domain>/.well-known/assetlinks.json` with `Content-Type: application/json`, HTTP 200, no redirects, and no authentication.
4. Verify on a device with `adb shell pm get-app-links <application-id>` or by opening a link on the institute domain.

## iOS Universal Links Verification

For each institute domain, generate and host `https://<institute-domain>/.well-known/apple-app-site-association` (no `.json` extension):

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "<APPLE_TEAM_ID>.<IOS_BUNDLE_ID>",
        "paths": ["*"]
      }
    ]
  }
}
```

Steps:

1. Fill in the institute's Apple Team ID and iOS bundle ID.
2. Serve the file at `https://<institute-domain>/.well-known/apple-app-site-association` with `Content-Type: application/json`, HTTP 200, no redirects, and valid TLS.
3. Ensure the institute's App ID and provisioning profile have the Associated Domains capability enabled for its domain.
4. Verify with a Universal Link on a device after the association is picked up (or after reinstalling the app).

Post-build verification checks:

- **Entitlements in the built `.app`:** Run `codesign -d --entitlements :- app/build/ios/iphoneos/Runner.app` and confirm `com.apple.developer.associated-domains` lists `applinks:<institute-domain>`.
- **Hosted AASA endpoint:** Run `curl -i https://<institute-domain>/.well-known/apple-app-site-association` and confirm it returns `HTTP/2 200` (or `HTTP/1.1 200 OK`) with `Content-Type: application/json` and no `301`/`302` redirects.

## Flutter Navigation Flow

Incoming links are delivered to `GoRouter` by Flutter's built-in deep linking (`flutter_deeplinking_enabled` on Android, `FlutterDeepLinkingEnabled` on iOS):

- `/` maps to `/home`.
- Web paths such as `/courses/:courseId/contents/:id`, `/p/:slug`, and `/products/:slug` are normalized by `DeepLinkHandler`.
- Internal host checks accept the platform domain (`testpress.in`), the configured tenant `domainUrl` from `InstituteSettings`, and the build's injected host defines, while rejecting spoofed suffixes.
- Unauthenticated links to protected routes redirect to `/login` with the relative target path preserved in `?redirect=`, then continue to the mapped app screen after login.
- Unknown or non-authorized hosts fall back safely to `/home`.
