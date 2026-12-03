## Context

`app/scripts/prepare_release.dart` already downloads `client.keystoreUrl` to `app/android/app/keystore.jks` and appends `android.injected.signing.*` properties to `app/android/gradle.properties`, which `app/android/app/build.gradle.kts` reads for `release` signing. However, `app/scripts/generate_client_app.dart` (invoked by `.github/workflows/generate_client_app.yaml`) runs through `runClientWorkflow` in `app/scripts/client_utils.dart` and never sets up release signing. Consequently, `Generate Android APK` falls back to an ephemeral runner debug keystore on every CI run, producing a new SHA-256 fingerprint on every build and breaking Android App Links verification.

## Goals / Non-Goals

**Goals:**
- Share a single Android release signing helper in `app/scripts/client_utils.dart` for downloading `keystore.jks` and injecting `android.injected.signing.*` into `app/android/gradle.properties`.
- Sign QA APKs in `generate_client_app.dart` with the client's release keystore whenever `client.keystoreUrl` is configured, falling back to debug signing when absent.
- Clean up downloaded `keystore.jks` after `generate_client_app.dart` finishes (while preserving it for `prepare_release.dart`, which is followed by a separate `flutter build appbundle` step).
- Print the ready-to-paste `assetlinks.json` JSON snippet (package name + SHA-256 certificate fingerprint) in `.github/workflows/generate_client_app.yaml` logs and `$GITHUB_STEP_SUMMARY`.

**Non-Goals:**
- Modifying the `testpress_python` backend `assetlinks.json` endpoint or admin models.
- Changing `deploy.yml` / `android-release.yml` Play Store release workflows.
- Failing `generate-apk` builds when a client has no `keystoreUrl` configured.

## Decisions

1. **Shared signing helper in `client_utils.dart`:**
   - Extract `configureAndroidReleaseSigning(ClientConfig client, String appDirPath)` into `app/scripts/client_utils.dart` returning `Future<String?>` (the absolute path to `app/android/app/keystore.jks` if downloaded, or `null`).
   - Rationale: Eliminates duplication between `prepare_release.dart` and `generate_client_app.dart` and ensures identical `gradle.properties` injection.
   - Alternative considered: Calling `prepare_release.dart` from `generate_client_app.yaml`. Rejected because `prepare_release.dart` leaves `release_metadata.json` and modified native files behind, whereas `generate_client_app.dart` automatically cleans up temporary files and restores git state.

2. **Cleanup in `generate_client_app.dart`:**
   - Track the downloaded `keystore.jks` file in `generate_client_app.dart` (e.g., deleting it in a `try/finally` around `flutter build apk`) so `runClientWorkflow` restores `gradle.properties` via `restoreGitChanges` and no untracked `keystore.jks` remains.

3. **Extracting APK signing info in `generate_client_app.yaml`:**
   - Add a workflow step after `Generate Android APK` (before `Upload APK Artifact`) that locates the built `*.apk`, extracts the `applicationId` (from `app/android/app/build.gradle.kts` or `apkanalyzer`/`aapt`) and the SHA-256 certificate fingerprint (via `apksigner verify --print-certs` or `keytool -printcert -jarfile`), and prints the `assetlinks.json` array to stdout and `$GITHUB_STEP_SUMMARY`.
   - Rationale: Works for both release-signed and debug-signed APKs without requiring `adb` or a physical device.

## Risks / Trade-offs

- **Client missing `keystore_file` in backend config** → `configureAndroidReleaseSigning` logs a warning/skip and falls back to debug signing; the workflow still prints the actual SHA-256 of the built APK so QA can copy it if needed.
- **`apksigner` not on default `PATH` on `ubuntu-latest`** → Locate `apksigner` under `$ANDROID_HOME/build-tools/*` and fall back to `keytool -printcert -jarfile` (provided by `setup-java`).
