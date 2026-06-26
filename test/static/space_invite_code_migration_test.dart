import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('space invite code migration backfills legacy spaces', () {
    final sql = File(
      'supabase/migrations/20260611001700_space_invite_code_backfill.sql',
    ).readAsStringSync();

    expect(sql, contains('update public.spaces'));
    expect(sql, contains('invite_code is null'));
    expect(sql, contains("upper(substr(replace(id::text, '-', ''), 1, 8))"));
    expect(sql, contains('set_space_invite_code'));
  });

  test('space invite lookup uses authenticated security-definer rpc', () {
    final sql = File(
      'supabase/migrations/20260626012000_space_invite_lookup_rpc.sql',
    ).readAsStringSync();

    expect(sql, contains('resolve_space_invite_code'));
    expect(sql, contains('security definer'));
    expect(sql, contains('s.deleted_at is null'));
    expect(sql, contains('regexp_replace'));
    expect(sql, contains('grant execute'));
    expect(sql, contains('to authenticated'));
  });
}
