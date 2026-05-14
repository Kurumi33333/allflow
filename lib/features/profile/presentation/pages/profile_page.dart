import 'package:flutter/material.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/courses/presentation/pages/courses_page.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const _menuSections = [
    _MenuSectionData('空间与协作', [
      _MenuItemData(Icons.groups_outlined, '我的班级/小组', '查看已加入的协同空间'),
      _MenuItemData(Icons.add_home_work_outlined, '创建或加入空间', '使用邀请码加入班级'),
    ]),
    _MenuSectionData('工具', [
      _MenuItemData(Icons.calendar_today_outlined, '日历视图', '按月/周查看任务分布'),
      _MenuItemData(Icons.book_outlined, '课程与分类管理', '自定义你的任务分类'),
    ]),
    _MenuSectionData('其他', [
      _MenuItemData(Icons.help_outline, '帮助与反馈', '常见问题及建议'),
      _MenuItemData(Icons.info_outline, '关于 CampusTodo', '版本 v2.0'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          const Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text('校园先行者', style: theme.textTheme.titleLarge)),
          const SizedBox(height: 4),
          Center(
            child: Text('2024级 计算机科学与技术', style: theme.textTheme.bodySmall),
          ),
          const SizedBox(height: 32),
          ..._menuSections.map((section) => _MenuSection(section: section)),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('退出登录'),
                    content: const Text('Mock logout only. No real auth action is performed.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
                    ],
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('退出登录'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _MenuSectionData {
  const _MenuSectionData(this.title, this.items);

  final String title;
  final List<_MenuItemData> items;
}

class _MenuItemData {
  const _MenuItemData(this.icon, this.title, this.subtitle);

  final IconData icon;
  final String title;
  final String subtitle;
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.section});

  final _MenuSectionData section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            section.title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        ...section.items.map((item) => _MenuItem(item: item)),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.item});

  final _MenuItemData item;

  void _handleTap(BuildContext context) {
    switch (item.title) {
      case '我的班级/小组':
      case '创建或加入空间':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SpacesPage()),
        );
        break;
      case '日历视图':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CalendarPage()),
        );
        break;
      case '课程与分类管理':
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CoursesPage()),
        );
        break;
      case '帮助与反馈':
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('帮助与反馈'),
            content: const Text('Mock help center. FAQ and feedback entry can be connected later.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
            ],
          ),
        );
        break;
      case '关于 CampusTodo':
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('关于 CampusTodo'),
            content: const Text('Mock about dialog. Version v2.0.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
            ],
          ),
        );
        break;
      default:
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(item.title),
            content: const Text('Mock menu action.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(item.icon, size: 24, color: theme.colorScheme.onSurfaceVariant),
      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(item.subtitle, style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: () => _handleTap(context),
    );
  }
}
