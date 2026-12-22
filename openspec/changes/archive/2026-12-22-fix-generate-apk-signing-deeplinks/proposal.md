## Why

The `Generate Android APK` GitHub Action (`generate_client_app.yaml` / `generate_client_app.dart`) currently builds QA APKs without downloading the client's release `keystore.jks` or injecting signing properties into `gradle.properties`. As a result, every CI run signs the APK with an ephemeral runner debug key, causing the APK's SHA-256 certificate fingerprint to change on every build and breaking Android App Links (`/.well-known/assetlinks.json`) verification unless someone manually inspects the APK via `adb` and updates the backend after every build.

## What Changes

- Extract shared Android release signing setup (downloading `keystore.jks` when `client.keystoreUrl` is present and injecting `android.injected.signing.*` properties into `app/android/gradle.properties`) into `app/scripts/client_utils.dart` so both `prepare_release.dart` and `generate_client_app.dart` use the same signing behavior.
- Update `generate_client_app.dart` (via `runClientWorkflow` or its APK build flow) to sign generated APKs with the client's stored release keystore when available, falling back to debug signing only when no keystore is configured.
- Clean up any downloaded `keystore.jks` in temporary file cleanup so local/CI workspaces are not left dirty after `generate_client_app.dart` finishes.
- Update `.github/workflows/generate_client_app.yaml` to extract the built APK's package name and SHA-256 signing certificate fingerprint (via `apksigner` / `keytool`) and print the ready-to-copy `assetlinks.json` snippet in the workflow logs and GitHub Step Summary.

## Capabilities

### New Capabilities

### Modified Capabilities
- `client-automation`: Sign generated QA APKs with the client's release keystore when available (falling back to debug signing otherwise), and output the APK's `assetlinks.json` deep link configuration in the `Generate Android APK` workflow.

## Impact

- `app/scripts/client_utils.dart` (shared Android keystore download + `gradle.properties` signing injection helper)
- `app/scripts/prepare_release.dart` (reuse shared helper instead of duplicating keystore download/injection logic)
- `app/scripts/generate_client_app.dart` (use release signing when `keystoreUrl` is configured and ensure cleanup)
- `.github/workflows/generate_client_app.yaml` (print the `assetlinks.json` snippet from the built APK to logs and `$GITHUB_STEP_SUMMARY`)
