import 'package:allflow/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String authErrorDebugCategory(Object error) {
  final message =
      (error is AuthException ? error.message : error.toString()).toLowerCase();

  if (message.contains('failed host lookup') ||
      message.contains('unknown host') ||
      message.contains('name or service not known')) {
    return 'dns';
  }
  if (message.contains('handshakeexception') ||
      message.contains('certificate') ||
      message.contains('ssl')) {
    return 'tls';
  }
  if (message.contains('timeout') || message.contains('timed out')) {
    return 'timeout';
  }
  if (message.contains('connection refused')) return 'connection_refused';
  if (message.contains('connection reset')) return 'connection_reset';
  if (message.contains('network is unreachable')) return 'network_unreachable';

  if (error is AuthException) {
    final statusCode = int.tryParse(error.statusCode ?? '');
    if (statusCode != null) return 'http_$statusCode';
  }
  return error.runtimeType.toString();
}

String mapAuthError(Object error, AppLocalizations l10n) {
  final message =
      (error is AuthException ? error.message : error.toString()).toLowerCase();

  if (message.contains('network') ||
      message.contains('timeout') ||
      message.contains('timed out') ||
      message.contains('socket') ||
      message.contains('failed host lookup') ||
      message.contains('handshakeexception') ||
      message.contains('connection refused') ||
      message.contains('connection reset')) {
    return l10n.authNetworkError;
  }

  if (error is! AuthException) return l10n.authUnknownError;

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
  return l10n.authUnknownError;
}
