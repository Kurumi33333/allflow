import 'package:allflow/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String mapAuthError(Object error, AppLocalizations l10n) {
  if (error is! AuthException) {
    return l10n.authUnknownError;
  }

  final message = error.message.toLowerCase();

  if (message.contains('invalid login credentials')) {
    return l10n.authInvalidCredentials;
  }
  if (message.contains('email not confirmed')) {
    return l10n.authEmailNotConfirmed;
  }
  if (message.contains('user already registered')) {
    return l10n.authUserAlreadyRegistered;
  }
  if (message.contains('password')) {
    return l10n.authWeakPassword;
  }
  if (message.contains('email')) {
    return l10n.authInvalidEmail;
  }
  if (message.contains('network') ||
      message.contains('timeout') ||
      message.contains('socket')) {
    return l10n.authNetworkError;
  }

  return l10n.authUnknownError;
}
