## Context
`FestiveVideoOverlay` displays a transparent `WebViewWidget` loaded from `FestiveCampaignDto.validVideoOverlayUri` and reveals it once `document.querySelector('[data-festive-video]')` evaluates to true. Currently, `NavigationDelegate.onHttpError` unconditionally calls `setState(() => _visible = false)`.

## Design Decisions
- **Scope `onHttpError` to the overlay page request:** Extract a small helper `_matchesOverlayPage(Uri candidate, Uri overlayUri)` shared between `onNavigationRequest` and `onHttpError` that compares `scheme`, `authority`, and `path`.
- **Platform fallback when URI is absent:** On Android, `webview_flutter_android` populates `error.request?.uri` with the failing resource URL (e.g., `/favicon.ico` vs `/festives/app/video-player/`). On iOS WKWebView, `decidePolicyForNavigationResponse` triggers `onHttpError` only for document navigations with `error.request == null`. Therefore:
  - Read `final failedUri = error.request?.uri ?? error.response?.uri;`.
  - If `failedUri != null && !_matchesOverlayPage(failedUri, uri)`, ignore the error and keep the overlay's visibility intact.
  - Otherwise (overlay page failure or platform navigation response without URI), hide the overlay.
