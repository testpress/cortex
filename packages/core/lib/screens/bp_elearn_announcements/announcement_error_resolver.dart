import 'package:core/core.dart';

/// Resolves client-side ERP announcement error codes into localized UI strings.
///
/// Returns `null` when a server-provided message should be rendered by
/// [AppErrorView] directly.
String? resolveErpAnnouncementErrorMessage(
  AppLocalizations l10n,
  Object error,
) {
  if (error is! ApiException) return null;

  switch (error.errorCode) {
    case 'unauthenticated_student':
      return l10n.erpAnnouncementsErrorSignInRequired;
    case 'missing_announcement_id':
      return l10n.erpAnnouncementsErrorMissingId;
    case 'missing_api_key':
    case 'missing_base_url':
      return l10n.erpAnnouncementsErrorNotConfigured;
    case 'malformed_response':
      return l10n.erpAnnouncementsErrorUnexpectedResponse;
    default:
      if (error.message == 'unknown_error') {
        return l10n.errorGenericMessage;
      }
      return null;
  }
}
