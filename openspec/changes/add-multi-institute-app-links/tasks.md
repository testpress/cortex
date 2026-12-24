## 1. Platform Configuration

- [x] 1.1 Keep Android `autoVerify="true"` HTTPS App Links driven only by `deepLinkHost` / `whiteLabeledHost` placeholders with `pathPrefix="/"`.
- [x] 1.2 Remove hardcoded institute domain from tracked iOS entitlements and wire `Runner.entitlements` into Runner build configurations.
- [x] 1.3 Generate per-institute iOS Associated Domains entitlements from `ClientConfig` in release/client scripts.
- [x] 1.4 Inject `DEEP_LINK_HOST` / `WHITE_LABELED_HOST` Dart defines from `ClientConfig`.

## 2. Flutter Navigation and Auth Flow

- [x] 2.1 Resolve internal hosts dynamically from `InstituteSettings.domainUrl`, build-injected hosts, and platform domain in `DeepLinkHandler`.
- [x] 2.2 Pass dynamically resolved tenant host from `DeepLinkRoutes` redirect using `instituteSettingsProvider`.
- [x] 2.3 Preserve relative auth redirect normalization and route aliases.

## 3. Verification Artifacts & Documentation

- [x] 3.1 Remove shared `app/web/.well-known/*` files.
- [x] 3.2 Document parameterized per-institute `assetlinks.json` and `apple-app-site-association` templates in `docs/app-links.md`.

## 4. Tests

- [x] 4.1 Update tests to validate multi-institute dynamic host resolution and spoofed-domain rejection without institute-specific literals.
- [x] 4.2 Update route tests to cover cold-start/warm-start mapping, fallback, and auth redirect preservation.
