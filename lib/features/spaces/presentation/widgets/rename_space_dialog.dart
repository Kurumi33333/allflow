import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/shared/widgets/app_dialog_action_row.dart';
import 'package:flutter/material.dart';

Future<String?> showRenameSpaceDialog(
  BuildContext context,
  String currentName,
) {
  return showAppDialog<String>(
    context: context,
    builder: (_) => _RenameSpaceDialog(currentName: currentName),
  );
}

class _RenameSpaceDialog extends StatefulWidget {
  const _RenameSpaceDialog({required this.currentName});

  final String currentName;

  @override
  State<_RenameSpaceDialog> createState() => _RenameSpaceDialogState();
}

class _RenameSpaceDialogState extends State<_RenameSpaceDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: AppShapes.smoothRect(AppRadius.dialog),
      title: Text(l10n.spacesRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.spacesNameLabel),
      ),
      actions: [
        AppDialogActionRow(
          cancelLabel: l10n.commonCancel,
          confirmLabel: l10n.commonSave,
          onCancel: () => Navigator.of(context).pop(),
          onConfirm: () {
            final name = _controller.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop(name);
          },
        ),
      ],
    );
  }
}
