import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_stat_tiles.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:allflow/features/profile/presentation/pages/help_feedback_page.dart';
import 'package:allflow/features/settings/presentation/providers/app_metadata_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final packageInfo = ref.watch(appMetadataProvider).asData?.value;
    final user = Supabase.instance.client.auth.currentUser;
    final displayName = user?.userMetadata?['display_name'] as String? ??
        l10n.settingsProfileName;
    final email = user?.email ?? l10n.settingsProfileEmail;
    final bottomInset = AppPageLayoutTokens.bottomInset(context);

    return AppLargeTitlePageScaffold(
      title: l10n.navProfile,
      backgroundColor: AppColors.of(context).canvas,
      expandedHeight: AppLargeTitleTokens.compactExpandedHeight,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            bottomInset,
          ),
          sliver: SliverList.list(
            children: [
              ProfileUserCard(
                displayName: displayName,
                email: email,
              ),
              const SizedBox(height: AppSpacing.blockGap),
              const ProfileStatTiles(),
              const SizedBox(height: AppSpacing.blockGap),
              ProfileMenuSection(
                title: l10n.profileSectionOther,
                items: [
                  ProfileMenuItemData(
                    AppIcons.settings_outlined,
                    l10n.settingsTitle,
                    '',
                    ProfileMenuAction.settings,
                    iconColor: SettingsIconBadge.gray,
                  ),
                  ProfileMenuItemData(
                    AppIcons.help_outline,
                    l10n.profileMenuHelp,
                    l10n.profileMenuHelpSubtitle,
                    ProfileMenuAction.help,
                  ),
                  ProfileMenuItemData(
                    AppIcons.info_outline,
                    l10n.profileMenuAbout,
                    l10n.profileMenuAboutSubtitle(
                      packageInfo == null
                          ? '—'
                          : packageInfo.version + '+' + packageInfo.buildNumber,
                    ),
                    ProfileMenuAction.about,
                    iconColor: SettingsIconBadge.indigo,
                  ),
                ],
                onAction: (context, action) =>
                    _handleMenuAction(context, ref, action, packageInfo),
              ),
              const SizedBox(height: AppSpacing.blockGap),
              ProfileMenuSection(
                items: [
                  ProfileMenuItemData(
                    AppIcons.logout,
                    l10n.profileLogout,
                    '',
                    ProfileMenuAction.logout,
                    destructive: true,
                  ),
                ],
                onAction: (context, action) =>
                    _handleMenuAction(context, ref, action, packageInfo),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    ProfileMenuAction action,
    PackageInfo? packageInfo,
  ) {
    final l10n = context.l10n;
    switch (action) {
      case ProfileMenuAction.settings:
        Navigator.of(context).push(
          appSecondaryPageRoute(builder: (_) => const SettingsPage()),
        );
        break;
      case ProfileMenuAction.help:
        Navigator.of(context).push(
          appSecondaryPageRoute(builder: (_) => const HelpFeedbackPage()),
        );
        break;
      case ProfileMenuAction.about:
        showAppDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape: AppShapes.smoothRect(AppRadius.dialog),
            title: Text(l10n.profileAboutTitle),
            content: Text(
              l10n.profileAboutMessage(
                packageInfo?.version ?? '—',
                packageInfo?.buildNumber ?? '—',
              ),
            ),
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
      case ProfileMenuAction.logout:
        _confirmLogout(context, ref);
        break;
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.profileLogout,
      confirmLabel: l10n.profileLogout,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(personalCategoryRuleStoreProvider).clear();
    await Supabase.instance.client.auth.signOut();
    if (!context.mounted) return;
    context.go(AppRoutes.login);
  }
}
