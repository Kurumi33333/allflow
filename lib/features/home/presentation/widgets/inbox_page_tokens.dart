import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';

abstract final class InboxPageTokens {
  const InboxPageTokens._();

  static const int completedPageSize = 5;
  static const int completedLoadMoreStep = 5;
  static const double overdueAccentAlpha = 0.9;
  static const double cardBorderAlpha = 0.55;
  static const double cardRadius = AppSpacing.md4;

  static const double groupRadius = AppSpacing.lg;
  static const double groupRowInset = AppSpacing.xs2;

  /// Separator start: the title's leading edge, past the checkbox.
  static const double rowDividerIndent =
      InboxTaskRowTokens.rowHorizontalPadding +
          InboxTaskRowTokens.checkboxTapTargetSize;
  static const double groupHeaderTopGap = AppSpacing.md + AppSpacing.xs;
}
