import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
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
  late final TextEditingController _typeController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _typeController = TextEditingController(text: 'class');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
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
          TextField(
            controller: _typeController,
            decoration: const InputDecoration(labelText: '类型(class/group)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            final type = _typeController.text.trim();
            Navigator.of(context)
                .pop((name: name, type: type.isEmpty ? 'class' : type));
          },
          child: Text(l10n.commonSave),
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
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () {
            final code = _codeController.text.trim();
            if (code.isEmpty) return;
            Navigator.of(context).pop(code);
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
