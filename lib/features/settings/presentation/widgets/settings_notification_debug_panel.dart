import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class SettingsNotificationDebugPanel extends StatefulWidget {
  const SettingsNotificationDebugPanel({
    super.key,
    required this.onSendDebugNotification,
  });

  final Future<bool> Function() onSendDebugNotification;

  @override
  State<SettingsNotificationDebugPanel> createState() =>
      _SettingsNotificationDebugPanelState();
}

class _SettingsNotificationDebugPanelState
    extends State<SettingsNotificationDebugPanel> {
  bool _isSending = false;

  Future<void> _send() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      final sent = await widget.onSendDebugNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(sent ? '测试通知已发送' : '通知权限未开启'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: '发送测试通知',
      loading: _isSending,
      onPressed: _isSending ? null : _send,
    );
  }
}
