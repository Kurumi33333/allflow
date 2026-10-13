import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

Future<void> shareSpaceInvite({
  required BuildContext context,
  required Space space,
}) async {
  final inviteCode = space.resolvedInviteCode.trim();
  if (inviteCode.isEmpty) return;

  final l10n = context.l10n;
  final screenSize = MediaQuery.sizeOf(context);
  try {
    await SharePlus.instance.share(
      ShareParams(
        title: l10n.spacesShareInvite,
        text: l10n.spacesInviteShareMessage(space.name, inviteCode),
        sharePositionOrigin: Rect.fromLTWH(
          0,
          0,
          screenSize.width,
          screenSize.height,
        ),
      ),
    );
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: inviteCode));
    if (context.mounted) {
      showAppFeedbackSnackBar(context, l10n.spacesInviteShareFallbackCopied);
    }
  }
}
