# Design: Use Backend Step-Up Authentication Setting for Forum Access

## Approach
1. **Expose & Parse Backend Flag (`InstituteSettings`)**:
   - Backend `/api/v2.3/settings/` exposes `is_step_up_authentication_enabled` (boolean from `institute.is_step_up_authentication_enabled()`).
   - Add `final bool isStepUpAuthenticationEnabled;` (default `false`) to `InstituteSettings`, parsed from `json['is_step_up_authentication_enabled'] as bool? ?? false` and preserved in `toJson()`.
2. **Drive UI Gate from `instituteSettingsProvider`**:
   - In `DashboardDrawer`, read `ref.read(instituteSettingsProvider)?.isStepUpAuthenticationEnabled ?? false` and pass it into `ensureForumAccess(..., isStepUpAuthEnabled: ...)`.
   - In `ForumPasswordGate`, watch `ref.watch(instituteSettingsProvider.select((s) => s?.isStepUpAuthenticationEnabled ?? false))` so direct route entry blocks and prompts whenever backend settings enable step-up auth (and bypasses cleanly when disabled or missing).
3. **Remove Client Config Flag**:
   - Remove `"REQUIRE_FORUM_PASSWORD_REENTRY": true` from `config/elearn_brilliantpala.json` and remove all `REQUIRE_FORUM_PASSWORD_REENTRY` members from `AppConfig`.
