import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:flutter/material.dart';

class AppTopFadeOverlay extends StatelessWidget {
  const AppTopFadeOverlay({
    super.key,
    this.containerKey,
    this.surfaceColor,
  });

  static const appBarKey = ValueKey('app-top-fade-overlay-app-bar');
  static const scaffoldKey = ValueKey('app-top-fade-overlay-scaffold');

  final Key? containerKey;
  final Color? surfaceColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color =
        surfaceColor ?? (isDark ? AppColors.darkSurface : AppColors.background);
    return Container(
      key: containerKey,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(
              alpha: AppPageLayoutTokens.topActionFadeTopOpacity,
            ),
            color.withValues(
              alpha: AppPageLayoutTokens.topActionFadeMiddleOpacity,
            ),
            color.withValues(
              alpha: AppPageLayoutTokens.topActionFadeBottomOpacity,
            ),
          ],
          stops: AppPageLayoutTokens.topActionFadeStops,
        ),
      ),
    );
  }
}
