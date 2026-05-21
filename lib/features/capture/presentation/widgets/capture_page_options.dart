import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_page_body.dart';
import 'package:flutter/material.dart';

List<CapturePageOptionData> buildCapturePageOptions({
  required AppLocalizations l10n,
  required ColorScheme colorScheme,
  required bool saveSourceText,
}) {
  return [
    CapturePageOptionData(
      type: CapturePageOptionType.pasteText,
      icon: Icons.assignment_outlined,
      iconColor: colorScheme.primary,
      bgColor: colorScheme.primaryContainer,
      title: l10n.capturePasteText,
      subtitle: saveSourceText
          ? l10n.capturePasteTextSubtitle
          : l10n.captureSourceTextDisabled,
    ),
    CapturePageOptionData(
      type: CapturePageOptionType.voiceInput,
      icon: Icons.mic_none_outlined,
      iconColor: colorScheme.tertiary,
      bgColor: colorScheme.tertiaryContainer,
      title: l10n.captureVoiceInput,
      subtitle: l10n.captureVoiceInputSubtitle,
    ),
    CapturePageOptionData(
      type: CapturePageOptionType.manualEntry,
      icon: Icons.edit_outlined,
      iconColor: colorScheme.onSurface,
      bgColor: colorScheme.surfaceContainerHighest,
      title: l10n.captureManualEntry,
      subtitle: l10n.captureManualEntrySubtitle,
    ),
  ];
}
