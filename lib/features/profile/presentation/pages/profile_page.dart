import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/courses/presentation/pages/courses_page.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final user = Supabase.instance.client.auth.currentUser;
    final displayName =
        user?.userMetadata?['display_name'] as String? ?? l10n.settingsProfileName;
    final email = user?.email ?? l10n.settingsProfileEmail;

    return AppPageScaffold(
      title: l10n.profileTitle,
      children: [
        AppPageHeader(
          title: l10n.profileTitle,
          trailing: IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color:
                  isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        ProfileUserCard(
          displayName: displayName,
          email: email,
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SettingsPage()),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        ProfileMenuSection(
          title: l10n.profileSectionTools,
          items: [
            ProfileMenuItemData(
              Icons.book_outlined,
              l10n.profileMenuCourses,
              l10n.profileMenuCoursesSubtitle,
              ProfileMenuAction.courses,
            ),
          ],
          onAction: _handleMenuAction,
        ),
        ProfileMenuSection(
          title: l10n.profileSectionOther,
          items: [
            ProfileMenuItemData(
              Icons.help_outline,
              l10n.profileMenuHelp,
              l10n.profileMenuHelpSubtitle,
              ProfileMenuAction.help,
            ),
            ProfileMenuItemData(
              Icons.info_outline,
              l10n.profileMenuAbout,
              l10n.profileMenuAboutSubtitle,
              ProfileMenuAction.about,
            ),
          ],
          onAction: _handleMenuAction,
        ),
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
                context.go(AppRoutes.login);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? AppColors.darkError : AppColors.error,
                side: BorderSide(
                  color: isDark ? AppColors.darkError : AppColors.error,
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

  void _handleMenuAction(BuildContext context, ProfileMenuAction action) {
    final l10n = context.l10n;
    switch (action) {
      case ProfileMenuAction.courses:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CoursesPage()),
        );
        break;
      case ProfileMenuAction.help:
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
                child: Text(l10n.commonClose),
              ),
            ],
          ),
        );
        break;
      case ProfileMenuAction.about:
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
                child: Text(l10n.commonClose),
              ),
            ],
          ),
        );
        break;
    }
  }
}
