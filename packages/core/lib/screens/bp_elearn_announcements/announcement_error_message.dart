import 'package:core/core.dart';

/// Maps [error] to a localized body string so [AppErrorView] never displays raw
/// exception text.
String localizedAnnouncementErrorMessage(AppLocalizations l10n, Object error) {
  if (error is ApiException) {
    switch (error.type) {
      case ApiErrorType.unauthorized:
      case ApiErrorType.forbidden:
        return l10n.sessionExpiredFallbackMessage;
      case ApiErrorType.serverError:
        return l10n.errorServerMessage;
      case ApiErrorType.noInternet:
        return l10n.errorSetupConnectionMessage;
      default:
        return l10n.errorGenericMessage;
    }
  }
  return l10n.errorGenericMessage;
}
