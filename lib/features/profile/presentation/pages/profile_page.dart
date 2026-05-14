import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/courses/presentation/pages/courses_page.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';

enum _ProfileMenuAction { mySpaces, joinSpace, calendar, courses, help, about }

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final menuSections = [
      _MenuSectionData(l10n.profileSectionSpaces, [
        _MenuItemData(Icons.groups_outlined, l10n.profileMenuMySpaces,
            l10n.profileMenuMySpacesSubtitle, _ProfileMenuAction.mySpaces),
        _MenuItemData(Icons.add_home_work_outlined, l10n.profileMenuJoinSpace,
            l10n.profileMenuJoinSpaceSubtitle, _ProfileMenuAction.joinSpace),
      ]),
      _MenuSectionData(l10n.profileSectionTools, [
        _MenuItemData(Icons.calendar_today_outlined, l10n.profileMenuCalendar,
            l10n.profileMenuCalendarSubtitle, _ProfileMenuAction.calendar),
        _MenuItemData(Icons.book_outlined, l10n.profileMenuCourses,
            l10n.profileMenuCoursesSubtitle, _ProfileMenuAction.courses),
      ]),
      _MenuSectionData(l10n.profileSectionOther, [
        _MenuItemData(Icons.help_outline, l10n.profileMenuHelp,
            l10n.profileMenuHelpSubtitle, _ProfileMenuAction.help),
        _MenuItemData(Icons.info_outline, l10n.profileMenuAbout,
            l10n.profileMenuAboutSubtitle, _ProfileMenuAction.about),
      ]),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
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
          Center(
              child: Text(l10n.settingsProfileName,
                  style: theme.textTheme.titleLarge)),
          const SizedBox(height: 4),
          Center(
            child: Text(l10n.profileMajor, style: theme.textTheme.bodySmall),
          ),
          const SizedBox(height: 32),
          ...menuSections.map((section) => _MenuSection(section: section)),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.profileLogout),
                    content: Text(l10n.profileLogoutMessage),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.commonClose)),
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
              child: Text(l10n.profileLogout),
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
  const _MenuItemData(this.icon, this.title, this.subtitle, this.action);

  final IconData icon;
  final String title;
  final String subtitle;
  final _ProfileMenuAction action;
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
    final l10n = context.l10n;
    switch (item.action) {
      case _ProfileMenuAction.mySpaces:
      case _ProfileMenuAction.joinSpace:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SpacesPage()),
        );
        break;
      case _ProfileMenuAction.calendar:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CalendarPage()),
        );
        break;
      case _ProfileMenuAction.courses:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CoursesPage()),
        );
        break;
      case _ProfileMenuAction.help:
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.profileHelpTitle),
            content: Text(l10n.profileHelpMessage),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonClose)),
            ],
          ),
        );
        break;
      case _ProfileMenuAction.about:
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.profileAboutTitle),
            content: Text(l10n.profileAboutMessage),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonClose)),
            ],
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading:
          Icon(item.icon, size: 24, color: theme.colorScheme.onSurfaceVariant),
      title:
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(item.subtitle, style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
      onTap: () => _handleTap(context),
    );
  }
}
