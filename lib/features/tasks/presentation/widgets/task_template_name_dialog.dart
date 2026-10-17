import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

Future<String?> showTaskTemplateNameDialog({
  required BuildContext context,
  required String title,
  required String initialName,
}) {
  return showAppDialog<String>(
    context: context,
    builder: (dialogContext) => _TaskTemplateNameDialog(
      title: title,
      initialName: initialName,
    ),
  );
}

class _TaskTemplateNameDialog extends StatefulWidget {
  const _TaskTemplateNameDialog({
    required this.title,
    required this.initialName,
  });

  final String title;
  final String initialName;

  @override
  State<_TaskTemplateNameDialog> createState() =>
      _TaskTemplateNameDialogState();
}

class _TaskTemplateNameDialogState extends State<_TaskTemplateNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: context.l10n.spaceTaskTemplatesNameLabel,
        ),
      ),
      actions: [
        AppButton(
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
          backgroundColor: Colors.transparent,
          onPressed: () => Navigator.of(context).pop(),
          label: context.l10n.commonCancel,
        ),
        AppButton(
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
          backgroundColor: Colors.transparent,
          onPressed: () => Navigator.of(context).pop(_controller.text),
          label: context.l10n.commonSave,
        ),
      ],
    );
  }
}
