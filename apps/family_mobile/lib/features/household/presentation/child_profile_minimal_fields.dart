import 'package:ap_design_system/ap_design_system.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Shared Trust Layer editor for the released minimal ChildProfile allowlist.
///
/// Keeping this component shared prevents create and manage flows from
/// drifting into collecting exact birth dates, photos, voice, credentials or
/// unrestricted free text.
final class ChildProfileMinimalFieldsForm extends StatelessWidget {
  const ChildProfileMinimalFieldsForm({
    required this.draft,
    required this.nicknameController,
    required this.locked,
    required this.showValidation,
    required this.fieldIssues,
    required this.onNicknameChanged,
    required this.onAgeChanged,
    required this.onLanguageChanged,
    super.key,
  });

  final ChildProfileDraft draft;
  final TextEditingController nicknameController;
  final bool locked;
  final bool showValidation;
  final Set<ChildProfileFieldIssue> fieldIssues;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<ChildAgeBand?>? onAgeChanged;
  final ValueChanged<ChildLanguageMode?>? onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    return ApTrustIdentityFormSurface(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: ApSpacing.cardSmall,
            runSpacing: ApSpacing.cardSmall / 2,
            children: <Widget>[
              Text(
                copy.childProfileCreationNicknameLabel,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(
                copy.childProfileCreationOptionalLabel,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
            ],
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApTextField(
            label: copy.childProfileCreationNicknameLabel,
            showLabel: false,
            controller: nicknameController,
            enabled: !locked,
            maxLength: 80,
            showCounter: false,
            hintText: copy.childProfileCreationNicknameHint,
            helperText: copy.childProfileCreationNicknameHelper,
            errorText:
                fieldIssues.contains(ChildProfileFieldIssue.nicknameTooLong)
                ? copy.childProfileCreationNicknameTooLong
                : null,
            textInputAction: TextInputAction.next,
            onChanged: onNicknameChanged,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApSelectField(
            label: copy.childProfileCreationAgeLabel,
            hintText: copy.childProfileCreationAgeHint,
            value: draft.ageBand?.contractValue,
            enabled: !locked,
            items: <String, String>{
              for (final ChildAgeBand ageBand in ChildAgeBand.values)
                ageBand.contractValue: childAgeBandLabel(copy, ageBand),
            },
            helperText: copy.childProfileCreationAgeHelper,
            errorText:
                showValidation &&
                    fieldIssues.contains(ChildProfileFieldIssue.ageRequired)
                ? copy.childProfileCreationAgeRequired
                : null,
            onChanged: onAgeChanged == null
                ? null
                : (String? value) =>
                      onAgeChanged!(ChildAgeBand.fromContractValue(value)),
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool singleColumn =
                  textScale >= 1.7 || constraints.maxWidth < 280;
              return ApRadioGroup<ChildLanguageMode>(
                label: copy.childProfileCreationLanguageLabel,
                value: draft.languageMode,
                columns: singleColumn ? 1 : 3,
                showDescriptions:
                    singleColumn ||
                    MediaQuery.sizeOf(context).width >= ApBreakpoints.compact,
                options: <ApRadioOption<ChildLanguageMode>>[
                  ApRadioOption<ChildLanguageMode>(
                    value: ChildLanguageMode.vietnamese,
                    label: copy.childProfileCreationLanguageVietnamese,
                    description:
                        copy.childProfileCreationLanguageVietnameseDescription,
                  ),
                  ApRadioOption<ChildLanguageMode>(
                    value: ChildLanguageMode.bridgeVietnameseEnglish,
                    label: copy.childProfileCreationLanguageBridge,
                    description:
                        copy.childProfileCreationLanguageBridgeDescription,
                  ),
                  ApRadioOption<ChildLanguageMode>(
                    value: ChildLanguageMode.english,
                    label: copy.childProfileCreationLanguageEnglish,
                    description:
                        copy.childProfileCreationLanguageEnglishDescription,
                  ),
                ],
                errorText:
                    showValidation &&
                        fieldIssues.contains(
                          ChildProfileFieldIssue.languageRequired,
                        )
                    ? copy.childProfileCreationLanguageRequired
                    : null,
                onChanged: locked ? null : onLanguageChanged,
              );
            },
          ),
        ],
      ),
    );
  }
}

final class ChildProfileMinimalSummary extends StatelessWidget {
  const ChildProfileMinimalSummary({
    required this.draft,
    required this.semanticLabel,
    this.footnote,
    super.key,
  });

  final ChildProfileDraft draft;
  final String semanticLabel;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: ApColorTokens.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    color: ApColorTokens.navy,
                    size: 36,
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        copy.childProfileCreationNicknameLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
                        ),
                      ),
                      Text(
                        draft.nickname.trim().isEmpty
                            ? copy.childProfileCreationNoNickname
                            : draft.nickname.trim(),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: ApColorTokens.navy,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool stack =
                    constraints.maxWidth < 280 ||
                    MediaQuery.textScalerOf(context).scale(1) >= 1.7;
                final Widget age = _SummaryValue(
                  label: copy.childProfileCreationAgeLabel,
                  value: draft.ageBand == null
                      ? copy.childProfileCreationAgeHint
                      : childAgeBandLabel(copy, draft.ageBand!),
                );
                final Widget language = _SummaryValue(
                  label: copy.childProfileCreationLanguageLabel,
                  value: draft.languageMode == null
                      ? copy.childProfileCreationLanguageRequired
                      : childLanguageModeLabel(copy, draft.languageMode!),
                );
                return stack
                    ? Column(
                        children: <Widget>[
                          age,
                          const SizedBox(height: ApSpacing.cardSmall),
                          language,
                        ],
                      )
                    : Row(
                        children: <Widget>[
                          Expanded(child: age),
                          const SizedBox(width: ApSpacing.cardSmall),
                          Expanded(child: language),
                        ],
                      );
              },
            ),
            if (footnote case final String value) ...<Widget>[
              const SizedBox(height: ApSpacing.cardSmall),
              Text(
                '✓ $value',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.canvas,
      borderRadius: BorderRadius.circular(ApRadius.input),
      border: Border.all(color: ApColorTokens.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
          const SizedBox(height: ApSpacing.cardSmall / 4),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: ApColorTokens.ink),
          ),
        ],
      ),
    ),
  );
}

String childAgeBandLabel(AppLocalizations copy, ChildAgeBand value) =>
    switch (value) {
      ChildAgeBand.zeroToFiveMonths =>
        copy.childProfileCreationAgeZeroToFiveMonths,
      ChildAgeBand.sixToElevenMonths =>
        copy.childProfileCreationAgeSixToElevenMonths,
      ChildAgeBand.twelveToSeventeenMonths =>
        copy.childProfileCreationAgeTwelveToSeventeenMonths,
      ChildAgeBand.eighteenToTwentyThreeMonths =>
        copy.childProfileCreationAgeEighteenToTwentyThreeMonths,
      ChildAgeBand.twentyFourToThirtyFiveMonths =>
        copy.childProfileCreationAgeTwentyFourToThirtyFiveMonths,
      ChildAgeBand.thirtySixToFortySevenMonths =>
        copy.childProfileCreationAgeThirtySixToFortySevenMonths,
      ChildAgeBand.fortyEightToFiftyNineMonths =>
        copy.childProfileCreationAgeFortyEightToFiftyNineMonths,
    };

String childLanguageModeLabel(AppLocalizations copy, ChildLanguageMode value) =>
    switch (value) {
      ChildLanguageMode.vietnamese =>
        copy.childProfileCreationLanguageVietnamese,
      ChildLanguageMode.bridgeVietnameseEnglish =>
        copy.childProfileCreationLanguageBridge,
      ChildLanguageMode.english => copy.childProfileCreationLanguageEnglish,
    };
