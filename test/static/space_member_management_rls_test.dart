import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('space member management migration keeps active-member RLS helpers', () {
    final sql = File(
      'supabase/migrations/20260610001600_space_member_management.sql',
    ).readAsStringSync();

    expect(sql, contains('is_active_space_member'));
    expect(sql, contains('can_manage_space_members'));
    expect(sql, contains('transfer_space_ownership'));
    expect(sql, contains("status text not null default 'active'"));
    expect(sql, contains("status = 'pending'"));
    expect(sql, contains('SharedTasks select by active space members'));
  });
}
