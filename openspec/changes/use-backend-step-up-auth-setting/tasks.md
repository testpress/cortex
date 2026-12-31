## 1. Settings & Config Cleanup (`packages/core`, `config/`)

- [x] 1.1 Add `isStepUpAuthenticationEnabled` (`is_step_up_authentication_enabled`) to `InstituteSettings` in `packages/core/lib/data/config/institute_settings.dart`.
- [x] 1.2 Remove `REQUIRE_FORUM_PASSWORD_REENTRY` and its override from `packages/core/lib/data/config/app_config.dart` and `config/elearn_brilliantpala.json`.

## 2. Forum Gate Migration (`packages/testpress`)

- [x] 2.1 Update `ForumPasswordGate` and `ensureForumAccess` in `packages/testpress/lib/widgets/forum_password_gate.dart` and caller in `packages/testpress/lib/widgets/dashboard_drawer.dart` to use `instituteSettingsProvider`.

## 3. Tests & Verification

- [x] 3.1 Add `is_step_up_authentication_enabled` parsing/serialization tests in `packages/core/test/data/config/institute_settings_test.dart` and remove `AppConfig.requireForumPasswordReentry` test from `packages/core/test/data/auth/step_up_auth_provider_test.dart`.
- [x] 3.2 Update `packages/testpress/test/widgets/forum_password_gate_test.dart` to drive the gate via `instituteSettingsProvider`.
- [x] 3.3 Run `dart format`, `flutter analyze`, and tests in `packages/core` and `packages/testpress` (plus backend `tests/api/v2_3/settings/`).
