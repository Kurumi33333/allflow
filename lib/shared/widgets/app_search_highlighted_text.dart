import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/utils/search_text_matcher.dart';
import 'package:flutter/material.dart';

class AppSearchHighlightedText extends StatelessWidget {
  const AppSearchHighlightedText({
    super.key,
    required this.text,
    required this.query,
    required this.style,
    this.maxLines,
    this.overflow,
    this.textHeightBehavior,
  });

  final String text;
  final String query;
  final TextStyle style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextHeightBehavior? textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final match = matchSearchText(text, query);
    if (!match.matches || match.indices.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: overflow,
        textHeightBehavior: textHeightBehavior,
        style: style,
      );
    }

    final colors = AppColors.of(context);
    final highlightStyle = style.copyWith(
      backgroundColor: colors.primaryLight,
      color: colors.primary,
    );
    final spans = <TextSpan>[];
    var cursor = 0;
    while (cursor < text.length) {
      final highlighted = match.indices.contains(cursor);
      final start = cursor;
      while (cursor < text.length &&
          match.indices.contains(cursor) == highlighted) {
        cursor += 1;
      }
      spans.add(
        TextSpan(
          text: text.substring(start, cursor),
          style: highlighted ? highlightStyle : style,
        ),
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      textHeightBehavior: textHeightBehavior,
      style: style,
    );
  }
}
