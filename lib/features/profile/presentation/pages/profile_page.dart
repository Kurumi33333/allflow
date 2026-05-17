import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/courses/presentation/pages/courses_page.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _ProfileMenuAction { courses, help, about }

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final menuSections = [
      _MenuSectionData(l10n.profileSectionTools, [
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
    final user = Supabase.instance.client.auth.currentUser;
    final displayName =
        user?.userMetadata?['display_name'] as String? ?? l10n.settingsProfileName;
    final email = user?.email ?? l10n.settingsProfileEmail;
    return AppPageScaffold(
      title: l10n.profileTitle,
      actions: [
        IconButton(
          icon: Icon(Icons.settings_outlined,
              color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
      children: [
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            child: Icon(Icons.person,
                size: 40, color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Text(
            displayName,
            style: AppTypography.pageTitle.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: Text(
            email,
            style: AppTypography.meta.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        ...menuSections.map((section) => _MenuSection(section: section)),
        const SizedBox(height: AppSpacing.sectionGap),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: OutlinedButton(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (!context.mounted) return;
              context.go('/login');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(color: theme.colorScheme.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: Text(l10n.profileLogout),
          ),
        ),
        const SizedBox(height: 100),
      ],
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
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            top: AppSpacing.md,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            section.title,
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: section.items.asMap().entries.map((entry) {
              final isLast = entry.key == section.items.length - 1;
              return Column(
                children: [
                  _MenuItem(item: entry.value),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: AppSpacing.xl + AppSpacing.lg,
                      color: theme.colorScheme.outlineVariant,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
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
      leading: Icon(item.icon,
          size: 24, color: theme.colorScheme.onSurfaceVariant),
      title: Text(
        item.title,
        style: AppTypography.cardTitle.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        item.subtitle,
        style: AppTypography.meta.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(Icons.chevron_right,
          size: 20, color: theme.colorScheme.onSurfaceVariant),
      onTap: () => _handleTap(context),
    );
  }
}
