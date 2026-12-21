## Context

`ReviewQuestionCard` renders both `directionHtml` and the unified question/options/explanation HTML produced by `ReviewQuestionHtmlBuilder` inside `AppHtml` (`WebViewWidget`). Because `body` uses `overflow: hidden;` and `AppHtml` sizes itself dynamically via `#content.offsetHeight` (`HeightChannel`), any `<video>` or `<iframe>` without explicit responsive width and aspect-ratio containment either shrinks to Chromium's 300x150 default or overflows the WebView bounds when metadata loads or playback starts.

## Goals / Non-Goals

**Goals:**
- Ensure uploaded `<video>` explanations (including HD 720p/1080p and mobile viewports) fill 100% of the available container width with `height: auto`, `object-fit: contain`, and `preload="metadata"`, syncing height when `loadedmetadata` or `resize` fires.
- Ensure `<iframe>` embeds (including YouTube) fill 100% width with `aspect-ratio: 16 / 9` (or their explicit numeric `width`/`height` attribute ratio), eliminating 300x150 collapse.
- Prevent `'MessageChannel'` JavaScript channel registration from clobbering `window.MessageChannel` when `AppHtml.onMessage` is `null`.
- Support entering and exiting fullscreen cleanly on Android (`AndroidWebViewController.setCustomWidgetCallbacks`) using pure-Flutter `widgets.dart` routing (`PageRouteBuilder` + `PopScope`) in compliance with `packages/core/docs/ai_context.md`.

**Non-Goals:**
- Replacing `AppHtml` with `AppHtmlV2` inside `ReviewQuestionCard` (preserving MathJax and unified `.review-container` styling).
- Modifying video player SDK packages or backend HTML output.

## Decisions

1. **CSS & JS media sizing inside `AppHtml`:**
   - Separate `img, table` from `video` and `iframe` rules so `iframe` does not collapse under `height: auto` without `width: 100%` and `aspect-ratio`.
   - Avoid CSS `vh` units because `AppHtml` initially measures at `SizedBox(height: 1)` while `!_isReady`.
   - Run `setupMediaSizing()` from `cleanAll()` and `sendHeight()` (idempotent via `dataset.mediaSized`).
2. **Conditional `'MessageChannel'` registration & updates:**
   - Register `'MessageChannel'` only while `widget.onMessage != null` (reloading HTML when `onMessage` presence toggles in `didUpdateWidget` so Android WebView reflects channel changes) so embeds like YouTube can instantiate native `window.MessageChannel`.
3. **Pure-Flutter fullscreen route in `packages/core`:**
   - When `controller.platform` is `AndroidWebViewController`, push an opaque `PageRouteBuilder` on the root navigator (so fullscreen overlays shell navigation chrome) containing the custom widget inside `ColoredBox(color: design.colors.overlay.withValues(alpha: 1.0))` + `SafeArea` + `Center` + `PopScope`, keeping `_fullscreenRoute`, `_fullscreenNavigator`, and `_hideFullscreenCallback` synchronized across player exit (`onHideCustomWidget`), Android back navigation, and widget disposal.
