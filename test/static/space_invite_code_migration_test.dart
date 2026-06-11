import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('space invite code migration backfills legacy spaces', () {
    final sql = File(
      'supabase/migrations/20260611_0017_space_invite_code_backfill.sql',
    ).readAsStringSync();

    expect(sql, contains('update public.spaces'));
    expect(sql, contains('invite_code is null'));
    expect(sql, contains("upper(substr(replace(id::text, '-', ''), 1, 8))"));
    expect(sql, contains('set_space_invite_code'));
  });
}
