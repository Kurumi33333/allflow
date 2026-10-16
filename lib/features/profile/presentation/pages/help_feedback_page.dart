import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/profile/data/support_feedback_repository.dart';
import 'package:allflow/features/settings/presentation/providers/app_metadata_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_section_label.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _FeedbackCategory { bug, idea, other }

class HelpFeedbackPage extends ConsumerStatefulWidget {
  const HelpFeedbackPage({super.key});

  @override
  ConsumerState<HelpFeedbackPage> createState() => _HelpFeedbackPageState();
}

class _HelpFeedbackPageState extends ConsumerState<HelpFeedbackPage> {
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  _FeedbackCategory _category = _FeedbackCategory.bug;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final packageInfo = ref.read(appMetadataProvider).asData?.value;
      await ref.read(supportFeedbackRepositoryProvider).submit(
            category: switch (_category) {
              _FeedbackCategory.bug => 'bug',
              _FeedbackCategory.idea => 'idea',
              _FeedbackCategory.other => 'other',
            },
            message: _messageController.text,
            appVersion: packageInfo == null
                ? null
                : '${packageInfo.version}+${packageInfo.buildNumber}',
            platform: kIsWeb ? 'web' : defaultTargetPlatform.name,
          );
      if (!mounted) return;
      _messageController.clear();
      showAppFeedbackSnackBar(context, context.l10n.helpFeedbackSent);
    } catch (_) {
      if (!mounted) return;
      showAppFeedbackSnackBar(context, context.l10n.helpFeedbackFailed);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);

    return SettingsDetailPage(
      title: l10n.profileHelpTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.helpFeedbackIntro,
            style: AppTypography.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.blockGap),
          SettingsSectionLabel(
            isDark: isDark,
            title: l10n.helpFaqTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          SettingsSectionCard(
            isDark: isDark,
            children: [
              _HelpQuestion(
                title: l10n.helpFaqCaptureTitle,
                answer: l10n.helpFaqCaptureBody,
              ),
              const Divider(height: 1),
              _HelpQuestion(
                title: l10n.helpFaqReminderTitle,
                answer: l10n.helpFaqReminderBody,
              ),
              const Divider(height: 1),
              _HelpQuestion(
                title: l10n.helpFaqSyncTitle,
                answer: l10n.helpFaqSyncBody,
              ),
              const Divider(height: 1),
              _HelpQuestion(
                title: l10n.helpFaqDataTitle,
                answer: l10n.helpFaqDataBody,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          SettingsSectionLabel(
            isDark: isDark,
            title: l10n.helpFeedbackTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSegmentedControl<_FeedbackCategory>(
                    value: _category,
                    onChanged: (value) => setState(() => _category = value),
                    items: [
                      AppSegmentedControlItem(
                        value: _FeedbackCategory.bug,
                        label: l10n.helpFeedbackBug,
                      ),
                      AppSegmentedControlItem(
                        value: _FeedbackCategory.idea,
                        label: l10n.helpFeedbackIdea,
                      ),
                      AppSegmentedControlItem(
                        value: _FeedbackCategory.other,
                        label: l10n.helpFeedbackOther,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _messageController,
                    minLines: 5,
                    maxLines: 8,
                    maxLength: 4000,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.helpFeedbackHint,
                      alignLabelWithHint: true,
                      filled: true,
                      fillColor: colors.surfaceRaised,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide: BorderSide(color: colors.border),
                      ),
                    ),
                    validator: (value) => (value?.trim().length ?? 0) < 5
                        ? l10n.helpFeedbackTooShort
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n.helpFeedbackSubmit,
                    leading: Icon(AppIcons.send_outlined),
                    loading: _isSubmitting,
                    onPressed: _isSubmitting ? null : _submitFeedback,
                    size: AppActionSize.md,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _HelpQuestion extends StatelessWidget {
  const _HelpQuestion({required this.title, required this.answer});

  final String title;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      title: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(color: colors.textPrimary),
      ),
      iconColor: colors.textSecondary,
      collapsedIconColor: colors.textTertiary,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            answer,
            style: AppTypography.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
