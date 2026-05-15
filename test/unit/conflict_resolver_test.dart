import 'package:flutter_test/flutter_test.dart';
import 'package:allflow/data/sync/conflict_resolver.dart';

void main() {
  group('ConflictResolver', () {
    final resolver = ConflictResolver();

    test('remoteWins returns true when remote is newer', () {
      final local = {'updated_at': '2026-05-15T10:00:00.000'};
      final remote = {'updated_at': '2026-05-15T12:00:00.000'};
      expect(resolver.remoteWins(local: local, remote: remote), true);
    });

    test('remoteWins returns false when local is newer', () {
      final local = {'updated_at': '2026-05-15T14:00:00.000'};
      final remote = {'updated_at': '2026-05-15T12:00:00.000'};
      expect(resolver.remoteWins(local: local, remote: remote), false);
    });

    test('resolve returns remote when remote is newer', () {
      final local = {'updated_at': '2026-05-15T10:00:00.000', 'id': '1'};
      final remote = {'updated_at': '2026-05-15T12:00:00.000', 'id': '2'};
      final result = resolver.resolve(local: local, remote: remote);
      expect(result['id'], '2');
    });

    test('resolve returns local when local is newer', () {
      final local = {'updated_at': '2026-05-15T14:00:00.000', 'id': '1'};
      final remote = {'updated_at': '2026-05-15T12:00:00.000', 'id': '2'};
      final result = resolver.resolve(local: local, remote: remote);
      expect(result['id'], '1');
    });
  });
}
