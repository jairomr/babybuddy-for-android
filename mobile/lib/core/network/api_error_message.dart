import '../../l10n/app_localizations.dart';
import 'babybuddy_api.dart';

String apiErrorMessage(Object error, AppLocalizations l) {
  if (error is ApiException) {
    if ((error.status == 400 || error.status == 422) &&
        error.messages.isNotEmpty) {
      return error.messages.join('\n');
    }
    if (error.uncertain) return l.uncertainSave;
    return switch (error.status) {
      401 => l.sessionExpired,
      403 => l.permissionError,
      404 || 405 || 501 => l.apiUnavailable,
      409 => l.serverConflict,
      428 => l.serverConflict,
      460 => l.offlineUnavailable,
      400 || 422 => l.invalidRecord,
      495 => l.tlsError,
      _ => l.connectionError,
    };
  }
  if (error is FormatException) return l.invalidAddress;
  return l.connectionError;
}
