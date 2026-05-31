import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = Supabase.instance.client.auth.currentUser;
    final displayName = user?.userMetadata?['display_name'] as String? ??
        l10n.settingsProfileName;
    final email = user?.email ?? l10n.settingsProfileEmail;
    final topInset =
        MediaQuery.paddingOf(context).top + kToolbarHeight - AppSpacing.md - 30;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 136;

    return AppPageScaffold(
      title: l10n.profileTitle,
      safeArea: false,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        topInset,
        AppSpacing.pageHorizontal,
        bottomInset,
      ),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: AppIconButton(
            icon: AppIcons.settings_outlined,
            tooltip: l10n.settingsTitle,
            size: AppActionSize.md,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        ProfileUserCard(
          displayName: displayName,
          email: email,
          onLogout: () => _confirmLogout(context),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        ProfileMenuSection(
          title: l10n.profileSectionOther,
          items: [
            ProfileMenuItemData(
              AppIcons.help_outline,
              l10n.profileMenuHelp,
              l10n.profileMenuHelpSubtitle,
              ProfileMenuAction.help,
            ),
            ProfileMenuItemData(
              AppIcons.info_outline,
              l10n.profileMenuAbout,
              l10n.profileMenuAboutSubtitle,
              ProfileMenuAction.about,
            ),
          ],
          onAction: _handleMenuAction,
        ),
      ],
    );
  }

  void _handleMenuAction(BuildContext context, ProfileMenuAction action) {
    final l10n = context.l10n;
    switch (action) {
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
              AppButton(
                onPressed: () => Navigator.of(dialogContext).maybePop(),
                label: l10n.commonClose,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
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
              AppButton(
                onPressed: () => Navigator.of(dialogContext).maybePop(),
                label: l10n.commonClose,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          ),
        );
        break;
    }
  }

  void _confirmLogout(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(l10n.profileLogout),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(dialogContext).maybePop(),
            label: l10n.commonCancel,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            expand: false,
          ),
          AppButton(
            onPressed: () async {
              Navigator.of(dialogContext).maybePop();
              await Supabase.instance.client.auth.signOut();
              if (!context.mounted) return;
              context.go(AppRoutes.login);
            },
            label: l10n.profileLogout,
            variant: AppActionVariant.danger,
            size: AppActionSize.sm,
            expand: false,
          ),
        ],
      ),
    );
  }
}
