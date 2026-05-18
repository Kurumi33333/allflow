import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/courses/presentation/pages/courses_page.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _ProfileMenuAction { courses, help, about }

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
        user?.userMetadata?['display_name'] as String? ??
            l10n.settingsProfileName;
    final email = user?.email ?? l10n.settingsProfileEmail;
    return AppPageScaffold(
      title: l10n.profileTitle,
      children: [
        AppPageHeader(
          title: l10n.profileTitle,
          trailing: IconButton(
            icon: Icon(Icons.settings_outlined,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        _buildProfileCard(context, displayName, email),
        const SizedBox(height: AppSpacing.sectionGap),
        ...menuSections
            .map((section) => _MenuSection(section: section)),
        const SizedBox(height: AppSpacing.sectionGap),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                if (!context.mounted) return;
                context.go('/login');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    isDark ? AppColors.darkError : AppColors.error,
                side: BorderSide(
                  color:
                      isDark ? AppColors.darkError : AppColors.error,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              child: Text(l10n.profileLogout),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(
      BuildContext context, String displayName, String email) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor:
                isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
            child: Text(
              displayName.isNotEmpty
                  ? displayName.substring(0, 1).toUpperCase()
                  : 'U',
              style: TextStyle(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.edit_outlined,
                  size: 18,
                  color: isDark
                      ? AppColors.darkPrimary
                      : AppColors.primary),
            ),
          ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            style: AppTypography.captionBold.copyWith(
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
                      indent:
                          AppSpacing.xl + AppSpacing.lg,
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderSubtle,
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
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Text(l10n.profileHelpTitle),
            content: Text(l10n.profileHelpMessage),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).maybePop(),
                  child: Text(l10n.commonClose)),
            ],
          ),
        );
        break;
      case _ProfileMenuAction.about:
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Text(l10n.profileAboutTitle),
            content: Text(l10n.profileAboutMessage),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).maybePop(),
                  child: Text(l10n.commonClose)),
            ],
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => _handleTap(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: 18,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(item.icon,
                  size: 20,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: AppTypography.cardTitle.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: AppTypography.meta.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                size: 20,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
