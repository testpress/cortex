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

1. **Generic config-driven responsive asset resolution in `AppConfig`**
   - *Choice:* Read `LOGIN_BACKGROUND_MOBILE_PATH`, `LOGIN_BACKGROUND_TABLET_PORTRAIT_PATH`, `LOGIN_BACKGROUND_TABLET_LANDSCAPE_PATH`, and `HIDE_LOGIN_BRANDING_ON_BACKGROUND` from `--dart-define` / `--dart-define-from-file` (configured in `config/elearn_brilliantpala.json`, with `@visibleForTesting` overrides) and resolve them in `AppConfig.loginBackgroundImagePath({required bool isTablet, required bool isLandscape})`, returning `''` when unset.
   - *Rationale:* Follows the repository's feature-flag pattern (`enableAiDoubt`, `showExamTab`), avoids hardcoding client domains or client-specific asset paths in `core`, and keeps login backgrounds strictly opt-in so unconfigured clients do not accidentally render `assets/images/login_screen_image.png`.

2. **Shared `LoginBackgroundShell` in `packages/profile`**
   - *Choice:* Extract `LoginBackgroundShell` into `packages/profile/lib/widgets/login_background_shell.dart` and use it in both `LoginScreen` and `MobileLoginScreen`.
   - *Rationale:* Eliminates duplicate layout, scrim, card decoration, and asset-probe logic between the two login screens.

3. **Pre-probed asset availability cache via `DefaultAssetBundle.of(context).load(assetPath)`**
   - *Choice:* Pre-probe all configured non-empty variant paths in `didChangeDependencies` and cache per-path results in `LoginBackgroundShell` (retaining the last verified image path while any uncached path resolves, plus debug-mode `debugPrint` on load failure and `errorBuilder` fallback on `Image.asset` with `excludeFromSemantics: true`).
   - *Rationale:* Unconfigured builds immediately see `''` and stay on `design.colors.surface` + `LoginBranding()`, while configured builds already have portrait and landscape assets verified before rotation/resize so there is zero frame flicker.

4. **Contrast, scrim, and vertical placement**
   - *Choice:* Render a subtle full-screen scrim using design tokens (`design.colors.overlay` in dark mode, `design.colors.card` at low alpha in light mode), reserve proportional top spacing using named layout constants inside `SingleChildScrollView` when `hideLoginBrandingOnBackground` is enabled so baked-in top branding stays visible, and style the form container with `design.colors.card.withValues(alpha: ...)`, `design.colors.border`, and `design.shadows.floating`.
   - *Rationale:* Ensures WCAG AA readability over sky/building details and prevents keyboard overflow on compact screens.

## Risks / Trade-offs

- **Bundled asset size in `app/assets/images/`** → Three JPEGs total ~1.1 MB and follow the existing `brilliant_pala_logo.png` bundling pattern for Brilliant Pala until remote multi-variant assets are supported by the client runner.
- **Async asset bundle probe** → `DefaultAssetBundle.load` completes in a microtask; caching the last probed path prevents redundant loads on rebuilds and falls back seamlessly if absent.
