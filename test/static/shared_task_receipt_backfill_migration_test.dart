import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('supabase migration versions are full timestamp and unique', () {
    final migrationNames = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .toList();
    final versions = migrationNames.map((name) => name.split('_').first);

    for (final name in migrationNames) {
      expect(
        name,
        matches(RegExp(r'^\d{14}_.+\.sql$')),
        reason: '$name must use a 14 digit Supabase migration version',
      );
    }
    expect(versions.toSet(), hasLength(migrationNames.length));
  });

  test('shared task receipt backfill migration uses full timestamp filename',
      () {
    final migrations = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .toList();

    final backfillFiles = migrations
        .where((name) => name.contains('backfill_shared_task_receipts'))
        .toList();

    expect(backfillFiles, hasLength(1));
    expect(
      backfillFiles.single,
      matches(RegExp(r'^\d{14}_backfill_shared_task_receipts\.sql$')),
    );

    final sql =
        File('supabase/migrations/${backfillFiles.single}').readAsStringSync();
    expect(sql, contains('public.shared_task_receipts'));
    expect(sql, contains('public.tasks'));
    expect(sql, contains('shared_task_id is not null'));
    expect(sql, contains("'pulled'"));
  });

  test('shared task receipt migrations keep remote schema and RLS valid', () {
    final receiptSchemaFiles = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => name.contains('shared_task_receipts'))
        .where((name) => !name.contains('backfill'))
        .toList();

    expect(receiptSchemaFiles, hasLength(1));
    expect(
      receiptSchemaFiles.single,
      matches(RegExp(r'^\d{14}_shared_task_receipts\.sql$')),
    );

    final initialSql = File('supabase/migrations/${receiptSchemaFiles.single}')
        .readAsStringSync();
    expect(
        initialSql, contains('created_at timestamptz not null default now()'));

    final repairFiles = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => name.contains('repair_shared_task_receipt_sync'))
        .toList();

    expect(repairFiles, hasLength(1));
    expect(
      repairFiles.single,
      matches(RegExp(r'^\d{14}_repair_shared_task_receipt_sync\.sql$')),
    );

    final repairSql =
        File('supabase/migrations/${repairFiles.single}').readAsStringSync();
    expect(repairSql, contains('add column if not exists created_at'));
    expect(repairSql, contains('idx_receipts_user_status_created'));
    expect(repairSql, contains('public.is_active_space_member'));
    expect(repairSql, contains('insert into public.space_members'));
    expect(repairSql, contains('shared_task_id = null'));
  });
}
