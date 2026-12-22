## 1. Shared Android Release Signing

- [x] 1.1 Extract `configureAndroidReleaseSigning(ClientConfig client, String appDirPath)` into `app/scripts/client_utils.dart` to download `keystore.jks` and append `android.injected.signing.*` properties to `app/android/gradle.properties` when `client.keystoreUrl` is present.
- [x] 1.2 Update `app/scripts/prepare_release.dart` to call `configureAndroidReleaseSigning` instead of duplicating keystore download and `gradle.properties` injection logic.

## 2. QA APK Signing & Cleanup

- [x] 2.1 Update `app/scripts/generate_client_app.dart` to call `configureAndroidReleaseSigning` before invoking `flutter build apk`, falling back to debug signing when no keystore is configured.
- [x] 2.2 Ensure `app/scripts/generate_client_app.dart` deletes the downloaded `keystore.jks` in a `try/finally` block so the workspace stays clean after the build.

## 3. Workflow Asset Links Output

- [x] 3.1 Add a step in `.github/workflows/generate_client_app.yaml` (after `Generate Android APK` and before `Upload APK Artifact`) to extract the built APK's `package_name` and uppercase colon-separated SHA-256 fingerprint (via `apksigner` / `keytool`).
- [x] 3.2 Print the formatted `assetlinks.json` JSON array to stdout and append it to `$GITHUB_STEP_SUMMARY`.

## 4. Verification

- [x] 4.1 Run `dart analyze app/scripts/` and verify there are no static analysis errors or warnings.
- [x] 4.2 Validate `.github/workflows/generate_client_app.yaml` syntax and verify `openspec status --change "fix-generate-apk-signing-deeplinks"` is clean.
