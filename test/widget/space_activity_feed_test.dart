import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_activity_feed.dart';
import 'package:allflow/models/shared_task_update_event.dart';
import 'package:allflow/models/space_member.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('activity feed shows member names instead of user IDs',
      (tester) async {
    final now = DateTime(2026, 10, 10, 12);
    final events = [
      SharedTaskUpdateEvent(
        id: 'event-self',
        sharedTaskId: 'task-1',
        updatedBy: localUserId,
        changedFields: const ['created'],
        createdAt: now,
      ),
      SharedTaskUpdateEvent(
        id: 'event-member',
        sharedTaskId: 'task-1',
        updatedBy: 'member-2',
        changedFields: const ['title'],
        createdAt: now,
      ),
      SharedTaskUpdateEvent(
        id: 'event-unknown',
        sharedTaskId: 'task-1',
        updatedBy: 'removed-member-id',
        changedFields: const ['completed'],
        createdAt: now,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SpaceActivityFeed(
            events: events,
            members: [
              SpaceMember(
                id: 'membership-2',
                spaceId: 'space-1',
                userId: 'member-2',
                role: SpaceMemberRole.member,
                displayName: '张伟福',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('你发布了任务'), findsOneWidget);
    expect(find.text('张伟福修改了标题'), findsOneWidget);
    expect(find.text('成员完成了任务'), findsOneWidget);
    expect(find.text('member-2'), findsNothing);
    expect(find.text('removed-member-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
