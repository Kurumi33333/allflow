import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';

class TaskTemplatePickerSheet extends StatelessWidget {
  const TaskTemplatePickerSheet({
    super.key,
    required this.personalTemplates,
    required this.builtInTemplates,
    required this.onCanDelete,
    required this.onDelete,
    this.sharedTemplates = const [],
    this.showSharedSection = false,
  });

  final List<SpaceTaskTemplate> personalTemplates;
  final List<SpaceTaskTemplate> builtInTemplates;
  final List<SpaceTaskTemplate> sharedTemplates;
  final bool showSharedSection;
  final bool Function(SpaceTaskTemplate template) onCanDelete;
  final Future<void> Function(SpaceTaskTemplate template) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: AppBottomSheetScaffold(
        height: MediaQuery.sizeOf(context).height * 0.56,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                ),
                child: Text(
                  l10n.spaceTaskTemplatesPickerTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (showSharedSection) ...[
              SliverToBoxAdapter(
                child: _sectionLabel(
                  context,
                  l10n.spaceTaskTemplatesSpaceSection,
                ),
              ),
              if (sharedTemplates.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      0,
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                    ),
                    child: Text(
                      l10n.spaceTaskTemplatesNoShared,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                )
              else
                _templateRows(context, sharedTemplates),
            ],
            if (personalTemplates.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: _sectionLabel(
                  context,
                  l10n.spaceTaskTemplatesPersonalSection,
                ),
              ),
              _templateRows(context, personalTemplates),
            ],
            SliverToBoxAdapter(
              child: _sectionLabel(
                context,
                l10n.spaceTaskTemplatesBuiltInSection,
              ),
            ),
            _templateRows(context, builtInTemplates),
          ],
        ),
      ),
    );
  }

  Widget _templateRows(
    BuildContext context,
    List<SpaceTaskTemplate> templates,
  ) {
    return SliverList.builder(
      itemCount: templates.length,
      itemBuilder: (context, index) {
        final template = templates[index];
        final canDelete = onCanDelete(template);
        return AppActionRow(
          borderRadius: AppShapes.smoothBorderRadius(AppRadius.sm),
          leading: Icon(AppIcons.description_outlined),
          title: template.name,
          subtitle: template.title,
          onTap: () => Navigator.of(context).pop(template),
          trailing: canDelete
              ? AppIconButton(
                  tooltip: context.l10n.spaceTaskTemplatesDelete,
                  icon: AppIcons.delete_outline,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.sm,
                  shape: AppIconButtonShape.roundedRect,
                  shadowEnabled: false,
                  onPressed: () async => onDelete(template),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _sectionLabel(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.xs,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
