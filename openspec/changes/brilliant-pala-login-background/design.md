## Context

`LoginScreen` and `MobileLoginScreen` (`packages/profile`) currently render a `LoginBranding` header and form card centered over a plain `design.colors.surface` background. While `AppConfig.loginScreenImageLocalPath` (`assets/images/login_screen_image.png`) exists and `app/scripts/client_utils.dart` downloads `login_screen_image` for single-asset clients, neither login screen reads it, and Brilliant Pala (`brilliantpalalms.testpress.in`) provided three distinct aspect-ratio assets:
- Phone portrait: `900x2000`
- Tablet portrait: `1499x2000`
- Tablet landscape: `2000x1250`

Each Brilliant Pala image includes `"SINCE 1984 Brilliant STUDY CENTRE, PALA / E-Learning"` in the top sky area and the campus building along the bottom.

## Goals / Non-Goals

**Goals:**
- Display the matching Brilliant Pala background image responsively across phone portrait, tablet portrait, and tablet landscape without clipping key branding or distorting aspect ratio (`BoxFit.cover`).
- Keep the login form card, inputs, error text, and buttons clearly legible over the background in both light and dark modes.
- Avoid rendering a duplicate `LoginBranding` header over the baked-in Brilliant Pala logo when the Brilliant Pala background asset loads.
- Preserve the existing solid `design.colors.surface` + `LoginBranding` UI for all other clients (e.g., `lmsdemo`, `staging`) and when no background asset is bundled.
- Support both `LoginScreen` (password/Google/OTP entry) and `MobileLoginScreen` (phone OTP entry) via one shared widget.

**Non-Goals:**
- Altering authentication logic, parallel-login flows, or OTP routing.
- Introducing platform-specific visual branching (`Platform.isIOS` / `Platform.isAndroid`); responsiveness uses `LayoutBuilder` and `DeviceOrientationHelper.isTablet`.

## Decisions

1. **Responsive asset resolution in `AppConfig`**
   - *Choice:* Add `AppConfig.isBrilliantPala` (checking `apiBaseUrl.contains('brilliantpalalms.testpress.in')` with `@visibleForTesting static bool? isBrilliantPalaOverride`, matching `enableAiDoubtOverride`) and `AppConfig.loginBackgroundImagePath({required bool isTablet, required bool isLandscape})`.
   - *Rationale:* Mirrors how `AppConfig.instituteLogoPath` and `AppConfig.showExamResults` already select Brilliant Pala-specific assets without hardcoding them inside UI packages, while still falling back to `loginScreenImageLocalPath` for `run_client.dart` white-label builds.

2. **Shared `LoginBackgroundShell` in `packages/profile`**
   - *Choice:* Extract `LoginBackgroundShell` into `packages/profile/lib/widgets/login_background_shell.dart` and use it in both `LoginScreen` and `MobileLoginScreen`.
   - *Rationale:* Eliminates duplicate layout, scrim, card decoration, and asset-probe logic between the two login screens.

3. **Asset availability check via `DefaultAssetBundle.of(context).load(assetPath)`**
   - *Choice:* Verify whether the resolved `assetPath` exists in the active `AssetBundle` before switching to background-image mode (plus `errorBuilder` fallback on `Image.asset`).
   - *Rationale:* Generic builds (like `lmsdemo.testpress.in` or package unit tests) do not bundle `assets/images/login_screen_image.png`. Checking the bundle ensures missing assets gracefully keep the solid background and `LoginBranding()` rather than hiding branding or flashing an error widget.

4. **Contrast, scrim, and vertical placement**
   - *Choice:* Render a subtle full-screen scrim (`Colors.black` at low alpha in light mode and higher alpha in dark mode), reserve proportional top spacing (~20% of available height on Brilliant Pala layouts) inside `SingleChildScrollView` so the baked-in top `"E-Learning"` logo stays visible, and style the form container with `design.colors.card.withValues(alpha: 0.94)`, a `design.colors.border` border, and a soft elevation shadow.
   - *Rationale:* Ensures WCAG AA readability over sky/building details and prevents keyboard overflow on compact screens.

## Risks / Trade-offs

- **Bundled asset size in `app/assets/images/`** → Three JPEGs total ~1.1 MB and follow the existing `brilliant_pala_logo.png` bundling pattern for Brilliant Pala until remote multi-variant assets are supported by the client runner.
- **Async asset bundle probe** → `DefaultAssetBundle.load` completes in a microtask; caching the last probed path prevents redundant loads on rebuilds and falls back seamlessly if absent.
