## Context

Cortex is a single shared white-label Flutter codebase built for many institutes. Each institute build receives remote `ClientConfig` with its own API host, white-labeled host, Android package name, and iOS bundle ID. App Links and Universal Links therefore must not embed any institute domain in tracked code.

## Decisions

### Decision 1: Android hosts come only from manifest placeholders
- Keep the verified `autoVerify="true"` HTTPS intent filter with `pathPrefix="/"` driven by `${deepLinkHost}` and `${whiteLabeledHost}`.
- `app/android/gradle.properties` values are injected per build by `updateAndroidDeepLinkConfig`, so every client gets its own verified domain.

### Decision 2: iOS entitlements are generated per institute build
- Keep the tracked `Runner.entitlements` empty and wire `CODE_SIGN_ENTITLEMENTS` for Debug/Profile/Release Runner configurations with the Associated Domains capability enabled.
- Add `updateIosDeepLinkConfig` to write `com.apple.developer.associated-domains` entries (`applinks:<host>`) for the active client's unique hosts during `prepare_release.dart` and client run/generation workflows. Local/shared source stays domain-free.

### Decision 3: Dynamic tenant host resolution in Dart
- Inject `DEEP_LINK_HOST` and `WHITE_LABELED_HOST` from `ClientConfig` into Flutter build defines alongside `API_BASE_URL`.
- `DeepLinkHandler.isInternalHost` accepts the platform domain (`testpress.in`), the injected build hosts, the API host, and the tenant `domainUrl` host from `InstituteSettings`. It rejects suffix-spoofed hosts.
- `DeepLinkRoutes.redirect` reads the current `instituteSettingsProvider` and passes the resolved tenant host into `DeepLinkHandler.resolve`.
- `AuthRoutes.redirect` converts absolute platform URIs to relative `path?query` redirect targets so login/signup/OTP flows preserve deep links without allowing open redirects.

### Decision 4: Verification artifacts are deployment templates
- No `.well-known` files are stored in shared web assets. `docs/app-links.md` documents parameterized `assetlinks.json` and `apple-app-site-association` templates and per-institute hosting steps.
