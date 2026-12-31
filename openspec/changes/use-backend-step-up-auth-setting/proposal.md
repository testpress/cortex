# Change: Use Backend Step-Up Authentication Setting for Forum Access

## Why

Forum password re-entry (`REQUIRE_FORUM_PASSWORD_REENTRY`) was added as a compile-time flag in `config/elearn_brilliantpala.json` and `AppConfig` instead of reading the existing Step-Up Authentication toggle from the backend (`/api/v2.3/settings/`). Keeping institute feature toggles in per-client JSON configs requires code/config edits for every institute instead of using the backend settings API.

## What Changes

- Parse `is_step_up_authentication_enabled` (default `false`) in `InstituteSettings.fromJson` and serialize it in `InstituteSettings.toJson` (`packages/core/lib/data/config/institute_settings.dart`).
- Update `ensureForumAccess` and `ForumPasswordGate` (`packages/testpress/lib/widgets/forum_password_gate.dart`) plus `DashboardDrawer` (`packages/testpress/lib/widgets/dashboard_drawer.dart`) to read `instituteSettingsProvider` (`isStepUpAuthenticationEnabled`) instead of `AppConfig.requireForumPasswordReentry`.
- Remove `REQUIRE_FORUM_PASSWORD_REENTRY` (`_requireForumPasswordReentryFromEnv`, `requireForumPasswordReentryOverride`, and `requireForumPasswordReentry`) from `AppConfig` (`packages/core/lib/data/config/app_config.dart`) and remove `"REQUIRE_FORUM_PASSWORD_REENTRY": true` from `config/elearn_brilliantpala.json`.
- Update OpenSpec specs and tests in `packages/core` and `packages/testpress`.

## Capabilities

### Modified Capabilities
- `global-forum-feed`: Drive forum password re-entry from `InstituteSettings.isStepUpAuthenticationEnabled` instead of `AppConfig.requireForumPasswordReentry`.

## Impact

- `config/elearn_brilliantpala.json`
- `packages/core/lib/data/config/app_config.dart`
- `packages/core/lib/data/config/institute_settings.dart`
- `packages/testpress/lib/widgets/forum_password_gate.dart`
- `packages/testpress/lib/widgets/dashboard_drawer.dart`
- `packages/core/test/data/config/institute_settings_test.dart`
- `packages/core/test/data/auth/step_up_auth_provider_test.dart`
- `packages/testpress/test/widgets/forum_password_gate_test.dart`
- Companion backend PR (`testpress_python#13561`): Expose `is_step_up_authentication_enabled` in `InstitutePublicSerializer` (`/api/v2.3/settings/`).
