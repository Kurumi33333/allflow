import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';

enum ProductPolicyKind { privacy, terms }

class ProductPolicyPage extends StatelessWidget {
  const ProductPolicyPage({super.key, required this.kind});

  final ProductPolicyKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final isPrivacy = kind == ProductPolicyKind.privacy;
    final sections = isPrivacy
        ? [
            _PolicySectionData(
              l10n.privacyAccountHeading,
              l10n.privacyAccountBody,
            ),
            _PolicySectionData(
              l10n.privacyProcessingHeading,
              l10n.privacyProcessingBody,
            ),
            _PolicySectionData(
              l10n.privacyLocalHeading,
              l10n.privacyLocalBody,
            ),
            _PolicySectionData(
              l10n.privacySharingHeading,
              l10n.privacySharingBody,
            ),
            _PolicySectionData(
              l10n.privacyControlsHeading,
              l10n.privacyControlsBody,
            ),
          ]
        : [
            _PolicySectionData(l10n.termsUseHeading, l10n.termsUseBody),
            _PolicySectionData(
              l10n.termsContentHeading,
              l10n.termsContentBody,
            ),
            _PolicySectionData(l10n.termsAiHeading, l10n.termsAiBody),
            _PolicySectionData(
              l10n.termsOfflineHeading,
              l10n.termsOfflineBody,
            ),
            _PolicySectionData(
              l10n.termsAccountHeading,
              l10n.termsAccountBody,
            ),
          ];

    return AppPageScaffold(
      title: isPrivacy ? l10n.privacyTitle : l10n.termsTitle,
      children: [
        Text(
          l10n.policyDraftNotice,
          style: AppTypography.bodySmall.copyWith(
            color: colors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (isPrivacy) ...[
          _PolicySection(
            title: l10n.privacyIntroHeading,
            body: l10n.privacyIntro,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        for (var index = 0; index < sections.length; index++) ...[
          _PolicySection(
            title: sections[index].title,
            body: sections[index].body,
          ),
          if (index != sections.length - 1)
            const SizedBox(height: AppSpacing.lg),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _PolicySectionData {
  const _PolicySectionData(this.title, this.body);

  final String title;
  final String body;
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleMedium.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          body,
          style: AppTypography.bodyMedium.copyWith(
            color: colors.textSecondary,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}
