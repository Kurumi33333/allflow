import 'dart:async';

import 'package:allflow/features/spaces/presentation/pages/space_member_management_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_avatar.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final space = Space(
    id: 'space-1',
    name: '项目小组',
    type: 'group',
  );

  testWidgets('member and request loading is not presented as empty',
      (tester) async {
    final members = StreamController<List<SpaceMember>>();
    final requests = StreamController<List<SpaceMember>>();
    addTearDown(() async {
      await members.close();
      await requests.close();
    });

    await tester.pumpWidget(
      _buildManagementApp(
        space: space,
        overrides: [
          spaceMembersProvider.overrideWith((ref, _) => members.stream),
          spaceJoinRequestsProvider.overrideWith((ref, _) => requests.stream),
          spacePermissionProvider.overrideWith(
            (ref, _) async => const SpacePermission.owner(),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('暂无申请'), findsNothing);
    expect(find.text('暂无成员'), findsNothing);
    expect(find.byType(CupertinoActivityIndicator), findsNWidgets(2));
  });

  testWidgets('request stream failure is shown as an error, not an empty list',
      (tester) async {
    final owner = SpaceMember(
      id: 'owner',
      spaceId: space.id,
      userId: 'owner-id',
      role: SpaceMemberRole.owner,
      displayName: '群主',
    );
    await tester.pumpWidget(
      _buildManagementApp(
        space: space,
        overrides: [
          spaceMembersProvider.overrideWith(
            (ref, _) => Stream.value([owner]),
          ),
          spaceJoinRequestsProvider.overrideWith(
            (ref, _) => Stream.error(StateError('failed')),
          ),
          spacePermissionProvider.overrideWith(
            (ref, _) async => const SpacePermission.owner(),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('暂无申请'), findsNothing);
    expect(find.text('操作失败，请稍后重试。'), findsOneWidget);
    expect(find.text('群主'), findsNWidgets(2));
  });

  testWidgets('member row uses the profile photo when an avatar URL exists',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpaceMemberRow(
            member: SpaceMember(
              id: 'member',
              spaceId: space.id,
              userId: 'member-id',
              role: SpaceMemberRole.member,
              displayName: 'Theo',
              avatarUrl: 'https://example.test/avatar.png',
            ),
            roleLabel: '成员',
          ),
        ),
      ),
    );

    expect(find.byType(SpaceMemberAvatar), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<NetworkImage>());
    expect(
        (image.image as NetworkImage).url, 'https://example.test/avatar.png');
  });
}

Widget _buildManagementApp({
  required Space space,
  required List<Override> overrides,
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SpaceMemberManagementPage(space: space),
    ),
  );
}
