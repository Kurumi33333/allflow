import 'package:allflow/core/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';

/// The iOS toggle, tinted with the app's primary color.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.of(context).primary,
    );
  }
}
