import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class AppLottieState extends StatelessWidget {
  const AppLottieState({
    super.key,
    required this.title,
    this.message,
    this.asset,
    this.icon,
    this.action,
  });

  final String title;
  final String? message;
  final String? asset;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (asset != null) ...[
            Text('Lottie: $asset'),
            const SizedBox(height: 12),
          ] else
            Icon(icon ?? AppIcons.auto_awesome_outlined, size: 48),
          Text(title),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(message!, textAlign: TextAlign.center),
          ],
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}

