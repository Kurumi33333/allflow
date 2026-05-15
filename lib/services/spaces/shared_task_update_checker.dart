import 'package:allflow/data/remote/supabase_shared_task_client.dart';

class SharedTaskUpdateEvent {
  const SharedTaskUpdateEvent({
    required this.sharedTaskId,
    required this.updatedBy,
    required this.changedFields,
    required this.createdAt,
  });

  final String sharedTaskId;
  final String updatedBy;
  final Map<String, dynamic> changedFields;
  final DateTime createdAt;
}

class SharedTaskUpdateChecker {
  SharedTaskUpdateChecker(this._client);
  final SupabaseSharedTaskClient _client;

  Future<List<SharedTaskUpdateEvent>> checkForUpdates({
    required String sharedTaskId,
    required DateTime since,
  }) async {
    final rows = await _client.fetchUpdateEvents(sharedTaskId, since);
    return rows.map((r) {
      final changed = r['changed_fields'] as Map<String, dynamic>? ?? {};
      return SharedTaskUpdateEvent(
        sharedTaskId: r['shared_task_id'] as String,
        updatedBy: r['updated_by'] as String,
        changedFields: changed,
        createdAt: DateTime.parse(r['created_at'] as String),
      );
    }).toList();
  }

  static String describeChanges(Map<String, dynamic> changedFields) {
    final parts = <String>[];
    if (changedFields.containsKey('title')) parts.add('标题');
    if (changedFields.containsKey('due_at')) parts.add('截止时间');
    if (changedFields.containsKey('is_important')) parts.add('重要性');
    if (changedFields.containsKey('note')) parts.add('备注');
    if (changedFields.containsKey('source_text')) parts.add('来源');
    if (parts.isEmpty) return '内容已更新';
    return '以下字段已更新: ${parts.join("、")}';
  }
}
