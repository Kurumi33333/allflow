import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_text_action.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum AppDateTimePickerMode { date, time, dateAndTime }

/// iOS-style picker: wheels in a bottom sheet with Cancel/Done, replacing
/// Material's calendar dialog and clock dial. Date and time are picked in one
/// sheet when [mode] is [AppDateTimePickerMode.dateAndTime].
///
/// Resolves to the chosen value, or null when cancelled. The range is widened
/// to include [initial] so an old value never trips the picker's assertion.
Future<DateTime?> showAppDateTimePicker({
  required BuildContext context,
  required DateTime initial,
  AppDateTimePickerMode mode = AppDateTimePickerMode.dateAndTime,
  DateTime? minimum,
  DateTime? maximum,
  String? title,
}) {
  final min = minimum != null && initial.isBefore(minimum) ? initial : minimum;
  final max = maximum != null && initial.isAfter(maximum) ? initial : maximum;
  return showAppBottomSheet<DateTime>(
    context: context,
    builder: (_) => AppBottomSheetScaffold(
      child: _AppDateTimePickerSheet(
        initial: initial,
        mode: mode,
        minimum: min,
        maximum: max,
        title: title,
      ),
    ),
  );
}

class _AppDateTimePickerSheet extends StatefulWidget {
  const _AppDateTimePickerSheet({
    required this.initial,
    required this.mode,
    required this.minimum,
    required this.maximum,
    required this.title,
  });

  final DateTime initial;
  final AppDateTimePickerMode mode;
  final DateTime? minimum;
  final DateTime? maximum;
  final String? title;

  @override
  State<_AppDateTimePickerSheet> createState() =>
      _AppDateTimePickerSheetState();
}

class _AppDateTimePickerSheetState extends State<_AppDateTimePickerSheet> {
  static const double _wheelHeight = 216;

  late DateTime _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    return Column(
      key: const Key('app-date-time-picker'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            children: [
              AppTextAction(
                label: l10n.commonCancel,
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  widget.title ?? '',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              AppTextAction(
                key: const Key('app-date-time-picker-done'),
                label: l10n.commonConfirm,
                emphasized: true,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ],
          ),
        ),
        SizedBox(
          height: _wheelHeight,
          child: CupertinoDatePicker(
            mode: switch (widget.mode) {
              AppDateTimePickerMode.date => CupertinoDatePickerMode.date,
              AppDateTimePickerMode.time => CupertinoDatePickerMode.time,
              AppDateTimePickerMode.dateAndTime =>
                CupertinoDatePickerMode.dateAndTime,
            },
            initialDateTime: widget.initial,
            minimumDate: widget.minimum,
            maximumDate: widget.maximum,
            use24hFormat: true,
            dateOrder: DatePickerDateOrder.ymd,
            onDateTimeChanged: (value) => _selected = value,
          ),
        ),
      ],
    );
  }
}
