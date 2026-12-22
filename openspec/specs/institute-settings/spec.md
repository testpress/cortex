# institute-settings Specification

## Purpose
TBD - created by archiving change institute-login-settings. Update Purpose after archive.
## Requirements
### Requirement: Global Institute Settings
The system SHALL fetch and provide institute settings globally on app startup.

#### Scenario: First launch fetch
- **WHEN** the app starts up without cached settings
- **THEN** the system fetches settings from `/api/v2.3/settings/` before showing the app UI
- **AND** caches them locally

#### Scenario: Subsequent launch load
- **WHEN** the app starts up with cached settings
- **THEN** the system loads settings synchronously from cache to show the UI
- **AND** refreshes the cache in the background

### Requirement: Institute Messages Settings
The system SHALL parse `messages_enabled` and `messages_label` from the institute settings payload and expose them on `InstituteSettings`.

#### Scenario: Messages enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'messages_enabled': true` and `'messages_label': 'Support Desk'`
- **THEN** `InstituteSettings.messagesEnabled` evaluates to `true`
- **AND** `InstituteSettings.messagesLabel` evaluates to `'Support Desk'`

#### Scenario: Messages absent in settings
- **WHEN** the `/api/v2.3/settings/` response omits `messages_enabled`
- **THEN** `InstituteSettings.messagesEnabled` defaults to `false`
- **AND** `InstituteSettings.messagesLabel` defaults to `null`

### Requirement: WhatsApp OTP Settings
The system SHALL parse `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled` from the institute settings payload and expose them on `InstituteSettings`.

#### Scenario: WhatsApp OTP flags enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': true` and `'is_initial_whatsapp_otp_enabled': true`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `true`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` evaluates to `true`

#### Scenario: Resend-only WhatsApp OTP enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'is_whatsapp_otp_enabled': true` and `'is_initial_whatsapp_otp_enabled': false` (or omits `is_initial_whatsapp_otp_enabled`)
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` evaluates to `true`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` evaluates to `false`

#### Scenario: WhatsApp OTP flags absent in settings
- **WHEN** the `/api/v2.3/settings/` response omits `is_whatsapp_otp_enabled` and `is_initial_whatsapp_otp_enabled`
- **THEN** `InstituteSettings.isWhatsappOtpEnabled` defaults to `false`
- **AND** `InstituteSettings.isInitialWhatsappOtpEnabled` defaults to `false`

### Requirement: Institute Student Notes Settings
The system SHALL parse `student_notes_enabled` and `student_notes_label` from the institute settings payload and expose them on `InstituteSettings`.

#### Scenario: Student notes enabled in settings
- **WHEN** the `/api/v2.3/settings/` response contains `'student_notes_enabled': true` and `'student_notes_label': 'My Notebook'`
- **THEN** `InstituteSettings.studentNotesEnabled` evaluates to `true`
- **AND** `InstituteSettings.studentNotesLabel` evaluates to `'My Notebook'`

#### Scenario: Student notes absent in settings
- **WHEN** the `/api/v2.3/settings/` response omits `student_notes_enabled`
- **THEN** `InstituteSettings.studentNotesEnabled` defaults to `false`
- **AND** `InstituteSettings.studentNotesLabel` defaults to `null`

