import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_switch.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.isDark,
    required this.children,
  });

  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rowIndices = <int>[];
    for (var index = 0; index < children.length; index++) {
      if (children[index] is SettingsActionRow ||
          children[index] is SettingsSwitchRow) {
        rowIndices.add(index);
      }
    }

    final firstRowIndex = rowIndices.isEmpty ? -1 : rowIndices.first;
    final lastRowIndex = rowIndices.isEmpty ? -1 : rowIndices.last;
    final shapedChildren = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      final child = children[index];
      if (index != firstRowIndex && index != lastRowIndex) {
        shapedChildren.add(child);
        continue;
      }

      final isFirst = index == firstRowIndex;
      final isLast = index == lastRowIndex;
      shapedChildren.add(
        _SettingsRowInkShape(
          borderRadius: AppShapes.smoothBorderRadiusOnly(
            topLeft: isFirst ? AppSpacing.lg : 0,
            topRight: isFirst ? AppSpacing.lg : 0,
            bottomLeft: isLast ? AppSpacing.lg : 0,
            bottomRight: isLast ? AppSpacing.lg : 0,
          ),
          child: child,
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppSpacing.lg,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
      child: Material(
        color: Colors.transparent,
        shape: AppShapes.smoothRect(AppSpacing.lg),
        clipBehavior: Clip.antiAlias,
        child: Column(children: shapedChildren),
      ),
    );
  }
}

class SettingsActionRow extends StatelessWidget {
  const SettingsActionRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.onTap,
    required this.trailing,
    this.dense = false,
    this.waitForInkFeedback = true,
    this.badgeColor,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final VoidCallback? onTap;
  final Widget trailing;
  final bool dense;
  final bool waitForInkFeedback;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final borderRadius = _SettingsRowInkShape.maybeOf(context);

    return AppActionRow(
      leading: SettingsIconBadge(
        icon: icon,
        color: badgeColor ?? AppColors.of(context).primary,
      ),
      title: title,
      subtitle: subtitle,
      trailingValue: trailingValue,
      trailing: trailing,
      borderRadius: borderRadius,
      onTap: onTap == null
          ? null
          : !waitForInkFeedback
              ? onTap
              : () {
                  Future<void>.delayed(AppMotion.pressMinVisible, () {
                    if (context.mounted) onTap();
                  });
                },
      dense: dense,
      fixedHeight: AppActionTokens.settingsRowHeight,
    );
  }
}

class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.dense = false,
    this.badgeColor,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool dense;
  final Color? badgeColor;

  void _toggle(bool next) {
    HapticFeedback.selectionClick();
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    return SettingsActionRow(
      isDark: isDark,
      icon: icon,
      badgeColor: badgeColor,
      title: title,
      subtitle: subtitle,
      onTap: onChanged == null ? null : () => _toggle(!value),
      trailing: AppSwitch(
        value: value,
        onChanged: onChanged == null ? null : _toggle,
      ),
      dense: dense,
      waitForInkFeedback: false,
    );
  }
}

class SettingsChevron extends StatelessWidget {
  const SettingsChevron({
    super.key,
    required this.isDark,
  });

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return Icon(
      AppIcons.chevron_right,
      color: color,
      size: AppIconTokens.iconSizeSm,
    );
  }
}

class SettingsDetailPage extends StatelessWidget {
  const SettingsDetailPage({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppLargeTitlePageScaffold(
      title: title,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n?.navBack ?? 'Back',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.xl2,
          ),
          sliver: SliverToBoxAdapter(child: child),
        ),
      ],
    );
  }
}

void openSettingsDetail(
  BuildContext context, {
  required String title,
  required Widget child,
  bool wrapChild = true,
}) {
  Navigator.of(context).push(
    appSecondaryPageRoute(
      builder: (_) => SettingsDetailPage(
        title: title,
        child: wrapChild
            ? AppCard(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                borderRadius: AppSpacing.lg,
                showShadow: false,
                child: child,
              )
            : child,
      ),
    ),
  );
}

class _SettingsRowInkShape extends InheritedWidget {
  const _SettingsRowInkShape({
    required this.borderRadius,
    required super.child,
  });

  final BorderRadiusGeometry borderRadius;

  static BorderRadiusGeometry? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SettingsRowInkShape>()
      ?.borderRadius;

  @override
  bool updateShouldNotify(_SettingsRowInkShape oldWidget) =>
      borderRadius != oldWidget.borderRadius;
}
