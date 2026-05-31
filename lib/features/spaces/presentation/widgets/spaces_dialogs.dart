import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:flutter/material.dart';

typedef CreateSpaceResult = ({String name, String type});

Future<CreateSpaceResult?> showCreateSpaceDialog(BuildContext context) {
  return showDialog<CreateSpaceResult>(
    context: context,
    builder: (_) => const _CreateSpaceDialog(),
  );
}

Future<String?> showJoinSpaceDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _JoinSpaceDialog(),
  );
}

class _CreateSpaceDialog extends StatefulWidget {
  const _CreateSpaceDialog();

  @override
  State<_CreateSpaceDialog> createState() => _CreateSpaceDialogState();
}

class _CreateSpaceDialogState extends State<_CreateSpaceDialog> {
  late final TextEditingController _nameController;
  String _selectedType = 'class';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: Text(l10n.spacesCreateSpace),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: '空间名称'),
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('类型', style: Theme.of(context).textTheme.bodySmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSegmentedControl<String>(
            items: [
              AppSegmentedControlItem<String>(
                value: 'class',
                label: l10n.spacesTypeClass,
              ),
              AppSegmentedControlItem<String>(
                value: 'group',
                label: l10n.spacesTypeGroup,
              ),
            ],
            value: _selectedType,
            onChanged: (value) => setState(() => _selectedType = value),
          ),
        ],
      ),
      actions: [
        _DialogActionRow(
          onCancel: () => Navigator.of(context).pop(),
          onSave: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop((name: name, type: _selectedType));
          },
        ),
      ],
    );
  }
}

class _JoinSpaceDialog extends StatefulWidget {
  const _JoinSpaceDialog();

  @override
  State<_JoinSpaceDialog> createState() => _JoinSpaceDialogState();
}

class _JoinSpaceDialogState extends State<_JoinSpaceDialog> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: Text(l10n.spacesJoinSpace),
      content: TextField(
        controller: _codeController,
        decoration: InputDecoration(labelText: l10n.spacesJoinCode),
      ),
      actions: [
        _DialogActionRow(
          onCancel: () => Navigator.of(context).pop(),
          onSave: () {
            final code = _codeController.text.trim();
            if (code.isEmpty) return;
            Navigator.of(context).pop(code);
          },
        ),
      ],
    );
  }
}

class _DialogActionRow extends StatelessWidget {
  const _DialogActionRow({
    required this.onCancel,
    required this.onSave,
  });

  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: AppButton(
            onPressed: onCancel,
            label: l10n.commonCancel,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            onPressed: onSave,
            label: l10n.commonSave,
            variant: AppActionVariant.secondary,
            size: AppActionSize.sm,
          ),
        ),
      ],
    );
  }
}
