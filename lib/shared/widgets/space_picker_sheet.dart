import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<Space?> showSpacePickerSheet(BuildContext context) {
  return showModalBottomSheet<Space>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _SpacePickerSheet(),
  );
}

class _SpacePickerSheet extends ConsumerWidget {
  const _SpacePickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final spacesAsync = ref.watch(spacesProvider);

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.lg,
        ),
        decoration: ShapeDecoration(
          color: sheetColor,
          shape: AppShapes.smoothRect(AppRadius.sheet),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '发送到',
              style: AppTypography.headlineMedium.copyWith(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            spacesAsync.when(
              data: (spaces) {
                if (spaces.isEmpty) {
                  return _EmptyState(isDark: isDark);
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final space in spaces)
                      _SpacePickerItem(
                        space: space,
                        isDark: isDark,
                        onTap: () => Navigator.of(context).pop(space),
                      ),
                  ],
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
              error: (_, __) => _EmptyState(isDark: isDark),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpacePickerItem extends StatelessWidget {
  const _SpacePickerItem({
    required this.space,
    required this.isDark,
    required this.onTap,
  });

  final Space space;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isClass = space.type == 'class';
    final accent = isClass
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : Colors.white;
    final background = isClass
        ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
        : (isDark ? AppColors.darkSuccess : AppColors.success);
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return AppPressableSurface(
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          AppIconBadge(
            icon: isClass ? AppIcons.school_outlined : AppIcons.groups_outlined,
            backgroundColor: background,
            iconColor: accent,
            shape: AppIconBadgeShape.circle,
            size: AppIconTokens.badgeSizeLg,
            iconSize: AppIconTokens.iconSizeMd,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  space.name,
                  style: AppTypography.inboxTaskTitle.copyWith(
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isClass ? '班级' : '小组',
                  style: AppTypography.bodyLarge.copyWith(
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(
        child: Text(
          '暂无小组，去创建或加入一个吧',
          style: AppTypography.bodyLarge.copyWith(
            color: isDark
                ? AppColors.darkTextTertiary
                : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
