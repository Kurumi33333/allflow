import 'package:allflow/features/spaces/presentation/widgets/space_member_row.dart';
import 'package:allflow/models/space_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('memberDisplayName does not expose raw user ids', () {
    final member = SpaceMember(
      id: 'member-1',
      spaceId: 'space-1',
      userId: '3a74600d-c414-4a38-bfd8-f7bcdd48e0f9',
      role: SpaceMemberRole.member,
    );

    expect(memberDisplayName(member), '未命名用户');
  });

  test('memberDisplayName prefers trimmed display names', () {
    final member = SpaceMember(
      id: 'member-1',
      spaceId: 'space-1',
      userId: 'user-1',
      role: SpaceMemberRole.member,
      displayName: '  Theo  ',
    );

    expect(memberDisplayName(member), 'Theo');
  });
}
