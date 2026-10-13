import 'package:allflow/features/auth/presentation/auth_error_mapper.dart';
import 'package:allflow/l10n/app_localizations_zh.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsZh();

  test('maps transport exceptions to the network error', () {
    expect(
      mapAuthError(Exception('SocketException: Failed host lookup'), l10n),
      l10n.authNetworkError,
    );
  });

  test('classifies network errors without exposing their details', () {
    expect(
      authErrorDebugCategory(
        Exception('SocketException: Failed host lookup: private@example.com'),
      ),
      'dns',
    );
    expect(
      authErrorDebugCategory(Exception('HandshakeException: certificate')),
      'tls',
    );
    expect(
      authErrorDebugCategory(Exception('Connection timed out')),
      'timeout',
    );
  });

  test('keeps unrelated non-auth errors generic', () {
    expect(mapAuthError(FormatException('invalid response'), l10n),
        l10n.authUnknownError);
  });
}
