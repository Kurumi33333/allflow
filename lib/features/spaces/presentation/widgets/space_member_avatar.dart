import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/space_member.dart';
import 'package:flutter/material.dart';

class SpaceMemberAvatar extends StatelessWidget {
  const SpaceMemberAvatar({
    super.key,
    required this.member,
    required this.size,
    required this.borderWidth,
    required this.surfaceColor,
    required this.initialColor,
    this.accentColor,
    this.fallbackBackgroundColor,
  });

  final SpaceMember member;
  final double size;
  final double borderWidth;
  final Color surfaceColor;
  final Color initialColor;
  final Color? accentColor;
  final Color? fallbackBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final innerSize = size - borderWidth * 2;
    final avatarUrl = member.avatarUrl?.trim();
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        color: surfaceColor,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: avatarUrl == null || avatarUrl.isEmpty
            ? _MemberInitial(
                member: member,
                color: initialColor,
                accentColor: accentColor,
                backgroundColor: fallbackBackgroundColor,
              )
            : Image.network(
                avatarUrl,
                width: innerSize,
                height: innerSize,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _MemberInitial(
                  member: member,
                  color: initialColor,
                  accentColor: accentColor,
                  backgroundColor: fallbackBackgroundColor,
                ),
              ),
      ),
    );
  }
}

class _MemberInitial extends StatelessWidget {
  const _MemberInitial({
    required this.member,
    required this.color,
    this.accentColor,
    this.backgroundColor,
  });

  final SpaceMember member;
  final Color color;
  final Color? accentColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final name = member.displayName?.trim();
    final initial = name == null || name.isEmpty
        ? null
        : String.fromCharCode(name.runes.first).toUpperCase();
    return ColoredBox(
      color: backgroundColor ??
          accentColor?.withValues(alpha: 0.14) ??
          (Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkPrimaryLight
              : AppColors.primaryLight),
      child: Center(
        child: initial == null
            ? Icon(
                AppIcons.person,
                color: color,
                size: AppIconTokens.iconSizeSm,
              )
            : Text(
                initial,
                style: AppTypography.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
