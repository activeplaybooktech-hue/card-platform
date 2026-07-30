import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/household_creation/application/household_creation_controller.dart';
import 'package:family_mobile/features/household/household_creation/domain/household_creation.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class HouseholdCreationScreen extends ConsumerStatefulWidget {
  const HouseholdCreationScreen({
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    this.onCompleted,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final ValueChanged<HouseholdCreationReceipt>? onCompleted;

  @override
  ConsumerState<HouseholdCreationScreen> createState() =>
      _HouseholdCreationScreenState();
}

final class _HouseholdCreationScreenState
    extends ConsumerState<HouseholdCreationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(householdCreationControllerProvider.notifier).begin();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final HouseholdCreationModel model = ref.watch(
      householdCreationControllerProvider,
    );
    final HouseholdCreationController controller = ref.read(
      householdCreationControllerProvider.notifier,
    );
    final _HouseholdCreationVisualState visualState =
        _resolveHouseholdCreationVisualState(context, model);

    return HouseholdCreationView(
      model: model,
      onBack: () {
        controller.begin();
        widget.onBack();
      },
      onHelp: widget.onHelp,
      onNameChanged: controller.updateDisplayName,
      onPrimary: visualState == _HouseholdCreationVisualState.loading
          ? null
          : () async {
              switch (visualState) {
                case _HouseholdCreationVisualState.initial:
                case _HouseholdCreationVisualState.reducedMotion:
                case _HouseholdCreationVisualState.largeText:
                  await controller.submit();
                case _HouseholdCreationVisualState.success:
                  final ApScreenState<HouseholdCreationReceipt> screenState =
                      model.screenState;
                  if (screenState
                      case ApScreenContent<HouseholdCreationReceipt>(
                        value: final HouseholdCreationReceipt receipt,
                      )) {
                    final ValueChanged<HouseholdCreationReceipt>? destination =
                        widget.onCompleted;
                    if (destination == null) {
                      widget.onBack();
                    } else {
                      destination(receipt);
                    }
                  }
                case _HouseholdCreationVisualState.recoverable:
                case _HouseholdCreationVisualState.offline:
                  if (model.failureReason ==
                      HouseholdCreationFailureReason.idempotencyConflict) {
                    widget.onBack();
                  } else {
                    await controller.retry();
                  }
                case _HouseholdCreationVisualState.blocking:
                case _HouseholdCreationVisualState.permissionDenied:
                  widget.onBack();
                case _HouseholdCreationVisualState.sessionExpired:
                  widget.onSignIn();
                case _HouseholdCreationVisualState.loading:
                  break;
              }
            },
      onSecondary:
          visualState == _HouseholdCreationVisualState.blocking ||
              visualState == _HouseholdCreationVisualState.permissionDenied
          ? widget.onHelp
          : () {
              controller.begin();
              widget.onBack();
            },
    );
  }
}

final class HouseholdCreationView extends StatelessWidget {
  const HouseholdCreationView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onNameChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final HouseholdCreationModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final ValueChanged<String>? onNameChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _HouseholdCreationVisualState visualState =
        _resolveHouseholdCreationVisualState(context, model);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustHouseholdHeader(
            backSemanticLabel: copy.householdCreationBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.householdCreationHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApStateView<HouseholdCreationReceipt>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<HouseholdCreationReceipt> state,
                ) {
                  final _HouseholdCreationCopy visualCopy =
                      _householdCreationCopy(
                        copy,
                        visualState,
                        model.failureReason,
                      );
                  return ApStateTransition(
                    duration: ApMotionTokens.component,
                    child: _HouseholdCreationBody(
                      key: ValueKey<_HouseholdCreationVisualState>(visualState),
                      model: model,
                      visualState: visualState,
                      copy: visualCopy,
                      illustrationLabel:
                          copy.householdCreationIllustrationLabel,
                      settingsLabel: copy.householdCreationSettingsLabel,
                      displayNameLabel: copy.householdCreationNameLabel,
                      optionalLabel: copy.householdCreationOptionalLabel,
                      displayNameHint: copy.householdCreationNameHint,
                      displayNameError:
                          model.displayNameIssue ==
                              HouseholdDisplayNameIssue.tooLong
                          ? copy.householdCreationNameTooLong
                          : null,
                      regionLabel: copy.householdCreationRegionLabel,
                      regionValue: copy.householdCreationRegionVietnam,
                      languageLabel: copy.householdCreationLanguageLabel,
                      languageValue: copy.householdCreationLanguageVietnamese,
                      onNameChanged: onNameChanged,
                      onPrimary: onPrimary,
                      onSecondary: onSecondary,
                    ),
                  );
                },
          ),
        ],
      ),
    );
  }
}

final class _HouseholdCreationBody extends StatelessWidget {
  const _HouseholdCreationBody({
    required this.model,
    required this.visualState,
    required this.copy,
    required this.illustrationLabel,
    required this.settingsLabel,
    required this.displayNameLabel,
    required this.optionalLabel,
    required this.displayNameHint,
    required this.displayNameError,
    required this.regionLabel,
    required this.regionValue,
    required this.languageLabel,
    required this.languageValue,
    required this.onNameChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final HouseholdCreationModel model;
  final _HouseholdCreationVisualState visualState;
  final _HouseholdCreationCopy copy;
  final String illustrationLabel;
  final String settingsLabel;
  final String displayNameLabel;
  final String optionalLabel;
  final String displayNameHint;
  final String? displayNameError;
  final String regionLabel;
  final String regionValue;
  final String languageLabel;
  final String languageValue;
  final ValueChanged<String>? onNameChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _showDraft => switch (visualState) {
    _HouseholdCreationVisualState.blocking ||
    _HouseholdCreationVisualState.permissionDenied ||
    _HouseholdCreationVisualState.sessionExpired => false,
    _ => true,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final bool wideShort =
          constraints.maxWidth >= ApBreakpoints.medium &&
          MediaQuery.sizeOf(context).height < 900;
      final Widget introduction = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _HouseholdIllustration(
            semanticLabel: illustrationLabel,
            visualState: visualState,
            compact: constraints.maxWidth < ApBreakpoints.compact,
            largeText: largeText,
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          _HouseholdCreationHeading(copy: copy),
        ],
      );
      final Widget decision = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (_showDraft)
            _HouseholdCreationForm(
              model: model,
              enabled:
                  visualState == _HouseholdCreationVisualState.initial ||
                  visualState == _HouseholdCreationVisualState.reducedMotion ||
                  visualState == _HouseholdCreationVisualState.largeText,
              settingsLabel: settingsLabel,
              displayNameLabel: displayNameLabel,
              optionalLabel: optionalLabel,
              displayNameHint: displayNameHint,
              displayNameError: displayNameError,
              regionLabel: regionLabel,
              regionValue: regionValue,
              languageLabel: languageLabel,
              languageValue: languageValue,
              onNameChanged: onNameChanged,
            )
          else
            _HouseholdStateCard(
              visualState: visualState,
              message: copy.assuranceMessage,
            ),
          const SizedBox(height: ApSpacing.cardSmall),
          _HouseholdAssurance(
            visualState: visualState,
            title: copy.assuranceTitle,
            message: copy.assuranceMessage,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ApLayoutTokens.readableMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ApPrimaryButton(
                  label: copy.primary,
                  loading: visualState == _HouseholdCreationVisualState.loading,
                  loadingSemanticLabel: copy.assuranceTitle,
                  minimumHeight: ApComponentTokens.buttonMinHeight + 6,
                  trailingIcon:
                      visualState == _HouseholdCreationVisualState.loading
                      ? null
                      : _primaryIcon(visualState),
                  onPressed: onPrimary,
                ),
                const SizedBox(height: ApSpacing.cardSmall / 2),
                ApTertiaryButton(label: copy.secondary, onPressed: onSecondary),
                Text(
                  copy.footnote,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
                ),
              ],
            ),
          ),
        ],
      );

      if (wideShort) {
        return Padding(
          padding: const EdgeInsets.only(top: ApSpacing.cardSmall),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: introduction),
              const SizedBox(width: ApSpacing.groupLarge),
              Expanded(child: decision),
            ],
          ),
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          introduction,
          const SizedBox(height: ApSpacing.cardSmall),
          decision,
        ],
      );
    },
  );
}

final class _HouseholdCreationHeading extends StatelessWidget {
  const _HouseholdCreationHeading({required this.copy});

  final _HouseholdCreationCopy copy;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: Column(
        children: <Widget>[
          Text(
            copy.overline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ApColorTokens.teal,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          Semantics(
            header: true,
            child: Text(
              copy.title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: ApColorTokens.navy),
            ),
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          Text(
            copy.message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
      ),
    ),
  );
}

final class _HouseholdCreationForm extends StatelessWidget {
  const _HouseholdCreationForm({
    required this.model,
    required this.enabled,
    required this.settingsLabel,
    required this.displayNameLabel,
    required this.optionalLabel,
    required this.displayNameHint,
    required this.displayNameError,
    required this.regionLabel,
    required this.regionValue,
    required this.languageLabel,
    required this.languageValue,
    required this.onNameChanged,
  });

  final HouseholdCreationModel model;
  final bool enabled;
  final String settingsLabel;
  final String displayNameLabel;
  final String optionalLabel;
  final String displayNameHint;
  final String? displayNameError;
  final String regionLabel;
  final String regionValue;
  final String languageLabel;
  final String languageValue;
  final ValueChanged<String>? onNameChanged;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: ApLayoutTokens.readableMaxWidth,
    ),
    child: ApTrustIdentityFormSurface(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final Widget label = Text(
                displayNameLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ApColorTokens.ink,
                  fontWeight: FontWeight.w700,
                ),
              );
              final Widget optional = DecoratedBox(
                decoration: BoxDecoration(
                  color: ApColorTokens.teal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(ApRadius.button),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ApSpacing.cardSmall / 2,
                    vertical: ApSpacing.cardSmall / 4,
                  ),
                  child: Text(
                    optionalLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
              if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    label,
                    const SizedBox(height: ApSpacing.cardSmall / 2),
                    optional,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: label),
                  const SizedBox(width: ApSpacing.cardSmall / 2),
                  optional,
                ],
              );
            },
          ),
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApTextField(
            key: const ValueKey<String>('household-display-name-field'),
            label: displayNameLabel,
            showLabel: false,
            enabled: enabled,
            hintText: displayNameHint,
            errorText: displayNameError,
            textInputAction: TextInputAction.done,
            prefixIcon: const Icon(Icons.home_outlined),
            onChanged: onNameChanged,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          Semantics(
            container: true,
            label: settingsLabel,
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool stack =
                      constraints.maxWidth < 290 ||
                      MediaQuery.textScalerOf(context).scale(1) >= 1.7;
                  final List<Widget> cards = <Widget>[
                    _HouseholdSettingCard(
                      icon: Icons.public_rounded,
                      label: regionLabel,
                      value: regionValue,
                    ),
                    _HouseholdSettingCard(
                      icon: Icons.translate_rounded,
                      label: languageLabel,
                      value: languageValue,
                    ),
                  ];
                  if (stack) {
                    return Column(
                      children: <Widget>[
                        cards.first,
                        const SizedBox(height: ApSpacing.cardSmall / 2),
                        cards.last,
                      ],
                    );
                  }
                  return Row(
                    children: <Widget>[
                      Expanded(child: cards.first),
                      const SizedBox(width: ApSpacing.cardSmall / 2),
                      Expanded(child: cards.last),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

final class _HouseholdSettingCard extends StatelessWidget {
  const _HouseholdSettingCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.canvas.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(ApRadius.input),
      border: Border.all(color: ApColorTokens.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ApSpacing.cardSmall / 2,
        vertical: ApSpacing.cardSmall / 2,
      ),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: ApColorTokens.teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(ApRadius.input),
            ),
            child: SizedBox.square(
              dimension: ApComponentTokens.stateIconSize,
              child: Icon(icon, color: ApColorTokens.teal, size: 18),
            ),
          ),
          const SizedBox(width: ApSpacing.cardSmall / 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: ApColorTokens.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

final class _HouseholdAssurance extends StatelessWidget {
  const _HouseholdAssurance({
    required this.visualState,
    required this.title,
    required this.message,
  });

  final _HouseholdCreationVisualState visualState;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final Color tone = _householdTone(visualState);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: Semantics(
        container: true,
        label: '$title. $message',
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(ApRadius.input),
              border: Border.all(color: tone.withValues(alpha: 0.22)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ApSpacing.cardSmall * 0.75),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: ApComponentTokens.stateIconSize - 6,
                      child: Icon(
                        _stateIcon(visualState),
                        color: tone,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: ApSpacing.cardSmall * 0.75),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: ApColorTokens.ink,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: ApSpacing.cardSmall / 4),
                        Text(
                          message,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: ApColorTokens.softInk),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _HouseholdStateCard extends StatelessWidget {
  const _HouseholdStateCard({required this.visualState, required this.message});

  final _HouseholdCreationVisualState visualState;
  final String message;

  @override
  Widget build(BuildContext context) {
    final Color tone = _householdTone(visualState);
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: ApTrustIdentityFormSurface(
        child: Center(
          child: Column(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: ApComponentTokens.stateIconSize * 1.4,
                  child: Icon(_stateIcon(visualState), color: tone),
                ),
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _HouseholdIllustration extends StatelessWidget {
  const _HouseholdIllustration({
    required this.semanticLabel,
    required this.visualState,
    required this.compact,
    required this.largeText,
  });

  final String semanticLabel;
  final _HouseholdCreationVisualState visualState;
  final bool compact;
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    final double height = largeText ? 124 : (compact ? 158 : 190);
    final double coreWidth = largeText ? 98 : (compact ? 126 : 148);
    final double coreHeight = coreWidth * 0.86;
    final Color tone = _householdTone(visualState);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Positioned.fill(
                child: CustomPaint(
                  painter: _HouseholdIllustrationPainter(
                    tone: tone,
                    reduced:
                        visualState ==
                        _HouseholdCreationVisualState.reducedMotion,
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, largeText ? 3 : 9),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        ApColorTokens.navy,
                        visualState == _HouseholdCreationVisualState.blocking ||
                                visualState ==
                                    _HouseholdCreationVisualState
                                        .permissionDenied
                            ? ApColorTokens.softInk
                            : ApColorTokens.blue,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(ApRadius.stage),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.34),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: ApColorTokens.navy.withValues(alpha: 0.2),
                        blurRadius: ApSpacing.groupLarge,
                        offset: const Offset(0, ApSpacing.cardSmall),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: coreWidth,
                    height: coreHeight,
                    child: Icon(
                      Icons.home_outlined,
                      color: Colors.white,
                      size: coreWidth * 0.55,
                    ),
                  ),
                ),
              ),
              if (!largeText) ...<Widget>[
                Positioned(
                  left: math.max(12, compact ? 28 : 70),
                  top: height * 0.52,
                  child: _HouseholdMemberNode(color: ApColorTokens.teal),
                ),
                Positioned(
                  right: math.max(12, compact ? 28 : 70),
                  top: height * 0.4,
                  child: _HouseholdMemberNode(color: ApColorTokens.blue),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _HouseholdMemberNode extends StatelessWidget {
  const _HouseholdMemberNode({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.surface,
      borderRadius: BorderRadius.circular(ApRadius.input),
      border: Border.all(color: Colors.white, width: 4),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.ink.withValues(alpha: 0.12),
          blurRadius: ApSpacing.cardSmall,
          offset: const Offset(0, ApSpacing.cardSmall / 2),
        ),
      ],
    ),
    child: SizedBox.square(
      dimension: ApComponentTokens.buttonMinHeight,
      child: Icon(Icons.person_rounded, color: color, size: 30),
    ),
  );
}

final class _HouseholdIllustrationPainter extends CustomPainter {
  const _HouseholdIllustrationPainter({
    required this.tone,
    required this.reduced,
  });

  final Color tone;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final Paint glow = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              ApColorTokens.teal.withValues(alpha: 0.13),
              ApColorTokens.teal.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: size.height * 0.62),
          );
    canvas.drawCircle(center, size.height * 0.62, glow);

    final Paint grid = Paint()
      ..color = ApColorTokens.navy.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    final Rect gridArea = Rect.fromCenter(
      center: center,
      width: math.min(size.width * 0.62, 260),
      height: size.height * 0.72,
    );
    for (
      double x = gridArea.left;
      x <= gridArea.right;
      x += ApSpacing.cardSmall
    ) {
      canvas.drawLine(
        Offset(x, gridArea.top),
        Offset(x, gridArea.bottom),
        grid,
      );
    }
    for (
      double y = gridArea.top;
      y <= gridArea.bottom;
      y += ApSpacing.cardSmall
    ) {
      canvas.drawLine(
        Offset(gridArea.left, y),
        Offset(gridArea.right, y),
        grid,
      );
    }

    final Paint orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = tone.withValues(alpha: 0.3);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-math.pi / 24);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: math.min(size.width * 0.75, 300),
        height: size.height * 0.55,
      ),
      orbit,
    );
    canvas.restore();

    if (reduced) {
      return;
    }
    canvas.save();
    canvas.translate(size.width * 0.83, size.height * 0.18);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: ApSpacing.cardSmall / 2,
        height: ApSpacing.cardSmall / 2,
      ),
      Paint()..color = ApColorTokens.orange,
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.82),
      ApSpacing.cardSmall / 5,
      Paint()..color = ApColorTokens.purple,
    );
  }

  @override
  bool shouldRepaint(_HouseholdIllustrationPainter oldDelegate) =>
      oldDelegate.tone != tone || oldDelegate.reduced != reduced;
}

enum _HouseholdCreationVisualState {
  initial,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  reducedMotion,
  largeText,
}

_HouseholdCreationVisualState _resolveHouseholdCreationVisualState(
  BuildContext context,
  HouseholdCreationModel model,
) {
  if (model.screenState case ApScreenInitial<HouseholdCreationReceipt>()) {
    if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
      return _HouseholdCreationVisualState.largeText;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      return _HouseholdCreationVisualState.reducedMotion;
    }
  }
  return switch (model.screenState) {
    ApScreenInitial<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.initial,
    ApScreenLoading<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.loading,
    ApScreenContent<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.success,
    ApScreenRecoverableError<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.recoverable,
    ApScreenBlockingError<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.blocking,
    ApScreenOfflineWithCache<HouseholdCreationReceipt>() ||
    ApScreenOfflineWithoutCache<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.offline,
    ApScreenPermissionDenied<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.permissionDenied,
    ApScreenSessionExpired<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.sessionExpired,
    ApScreenEmpty<HouseholdCreationReceipt>() ||
    ApScreenPermissionRequired<HouseholdCreationReceipt>() ||
    ApScreenReadOnly<HouseholdCreationReceipt>() =>
      _HouseholdCreationVisualState.blocking,
  };
}

final class _HouseholdCreationCopy {
  const _HouseholdCreationCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.assuranceTitle,
    required this.assuranceMessage,
    required this.primary,
    required this.secondary,
    required this.footnote,
  });

  final String overline;
  final String title;
  final String message;
  final String assuranceTitle;
  final String assuranceMessage;
  final String primary;
  final String secondary;
  final String footnote;
}

_HouseholdCreationCopy _householdCreationCopy(
  AppLocalizations copy,
  _HouseholdCreationVisualState state,
  HouseholdCreationFailureReason? failureReason,
) => switch (state) {
  _HouseholdCreationVisualState.initial => _HouseholdCreationCopy(
    overline: copy.householdCreationDefaultOverline,
    title: copy.householdCreationDefaultTitle,
    message: copy.householdCreationDefaultMessage,
    assuranceTitle: copy.householdCreationDefaultAssuranceTitle,
    assuranceMessage: copy.householdCreationDefaultAssuranceMessage,
    primary: copy.householdCreationCreateAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationDefaultFootnote,
  ),
  _HouseholdCreationVisualState.loading => _HouseholdCreationCopy(
    overline: copy.householdCreationLoadingOverline,
    title: copy.householdCreationLoadingTitle,
    message: copy.householdCreationLoadingMessage,
    assuranceTitle: copy.householdCreationLoadingAssuranceTitle,
    assuranceMessage: copy.householdCreationLoadingAssuranceMessage,
    primary: copy.householdCreationLoadingAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationLoadingFootnote,
  ),
  _HouseholdCreationVisualState.success => _HouseholdCreationCopy(
    overline: copy.householdCreationSuccessOverline,
    title: copy.householdCreationSuccessTitle,
    message: copy.householdCreationSuccessMessage,
    assuranceTitle: copy.householdCreationSuccessAssuranceTitle,
    assuranceMessage: copy.householdCreationSuccessAssuranceMessage,
    primary: copy.householdCreationContinueAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationSuccessFootnote,
  ),
  _HouseholdCreationVisualState.recoverable => _recoverableCopy(
    copy,
    failureReason,
  ),
  _HouseholdCreationVisualState.blocking => _blockingCopy(copy, failureReason),
  _HouseholdCreationVisualState.offline => _HouseholdCreationCopy(
    overline: copy.householdCreationOfflineOverline,
    title: copy.householdCreationOfflineTitle,
    message: copy.householdCreationOfflineMessage,
    assuranceTitle: copy.householdCreationOfflineAssuranceTitle,
    assuranceMessage: copy.householdCreationOfflineAssuranceMessage,
    primary: copy.retryAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationOfflineFootnote,
  ),
  _HouseholdCreationVisualState.permissionDenied => _HouseholdCreationCopy(
    overline: copy.householdCreationDeniedOverline,
    title: copy.householdCreationDeniedTitle,
    message: copy.householdCreationDeniedMessage,
    assuranceTitle: copy.householdCreationDeniedAssuranceTitle,
    assuranceMessage: copy.householdCreationDeniedAssuranceMessage,
    primary: copy.backAction,
    secondary: copy.householdCreationHelpAction,
    footnote: copy.householdCreationDeniedFootnote,
  ),
  _HouseholdCreationVisualState.sessionExpired => _HouseholdCreationCopy(
    overline: copy.householdCreationExpiredOverline,
    title: copy.householdCreationExpiredTitle,
    message: copy.householdCreationExpiredMessage,
    assuranceTitle: copy.householdCreationExpiredAssuranceTitle,
    assuranceMessage: copy.householdCreationExpiredAssuranceMessage,
    primary: copy.signInAgainAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationExpiredFootnote,
  ),
  _HouseholdCreationVisualState.reducedMotion => _HouseholdCreationCopy(
    overline: copy.householdCreationDefaultOverline,
    title: copy.householdCreationDefaultTitle,
    message: copy.householdCreationReducedMotionMessage,
    assuranceTitle: copy.householdCreationDefaultAssuranceTitle,
    assuranceMessage: copy.householdCreationDefaultAssuranceMessage,
    primary: copy.householdCreationCreateAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationDefaultFootnote,
  ),
  _HouseholdCreationVisualState.largeText => _HouseholdCreationCopy(
    overline: copy.householdCreationDefaultOverline,
    title: copy.householdCreationLargeTitle,
    message: copy.householdCreationLargeMessage,
    assuranceTitle: copy.householdCreationDefaultAssuranceTitle,
    assuranceMessage: copy.householdCreationDefaultAssuranceMessage,
    primary: copy.householdCreationCreateAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationLargeFootnote,
  ),
};

_HouseholdCreationCopy _recoverableCopy(
  AppLocalizations copy,
  HouseholdCreationFailureReason? reason,
) {
  final bool conflict =
      reason == HouseholdCreationFailureReason.idempotencyConflict;
  return _HouseholdCreationCopy(
    overline: copy.householdCreationRecoverableOverline,
    title: conflict
        ? copy.householdCreationConflictTitle
        : copy.householdCreationRecoverableTitle,
    message: conflict
        ? copy.householdCreationConflictMessage
        : copy.householdCreationRecoverableMessage,
    assuranceTitle: copy.householdCreationRecoverableAssuranceTitle,
    assuranceMessage: conflict
        ? copy.householdCreationConflictAssuranceMessage
        : copy.householdCreationRecoverableAssuranceMessage,
    primary: conflict ? copy.backAction : copy.retryAction,
    secondary: copy.backAction,
    footnote: copy.householdCreationRecoverableFootnote,
  );
}

_HouseholdCreationCopy _blockingCopy(
  AppLocalizations copy,
  HouseholdCreationFailureReason? reason,
) {
  final bool limit = reason == HouseholdCreationFailureReason.memberLimit;
  return _HouseholdCreationCopy(
    overline: copy.householdCreationBlockingOverline,
    title: limit
        ? copy.householdCreationLimitTitle
        : copy.householdCreationBlockingTitle,
    message: limit
        ? copy.householdCreationLimitMessage
        : copy.householdCreationBlockingMessage,
    assuranceTitle: copy.householdCreationBlockingAssuranceTitle,
    assuranceMessage: copy.householdCreationBlockingAssuranceMessage,
    primary: copy.backAction,
    secondary: copy.householdCreationHelpAction,
    footnote: copy.householdCreationBlockingFootnote,
  );
}

Color _householdTone(_HouseholdCreationVisualState state) => switch (state) {
  _HouseholdCreationVisualState.initial ||
  _HouseholdCreationVisualState.success ||
  _HouseholdCreationVisualState.reducedMotion ||
  _HouseholdCreationVisualState.largeText => ApColorTokens.teal,
  _HouseholdCreationVisualState.loading => ApColorTokens.navy,
  _HouseholdCreationVisualState.recoverable ||
  _HouseholdCreationVisualState.offline => ApColorTokens.orange,
  _HouseholdCreationVisualState.blocking ||
  _HouseholdCreationVisualState.permissionDenied ||
  _HouseholdCreationVisualState.sessionExpired => ApColorTokens.coral,
};

IconData _stateIcon(_HouseholdCreationVisualState state) => switch (state) {
  _HouseholdCreationVisualState.initial ||
  _HouseholdCreationVisualState.success ||
  _HouseholdCreationVisualState.reducedMotion ||
  _HouseholdCreationVisualState.largeText => Icons.check_rounded,
  _HouseholdCreationVisualState.loading => Icons.hourglass_top_rounded,
  _HouseholdCreationVisualState.recoverable => Icons.refresh_rounded,
  _HouseholdCreationVisualState.offline => Icons.cloud_off_outlined,
  _HouseholdCreationVisualState.blocking => Icons.priority_high_rounded,
  _HouseholdCreationVisualState.permissionDenied => Icons.lock_outline_rounded,
  _HouseholdCreationVisualState.sessionExpired => Icons.schedule_rounded,
};

IconData _primaryIcon(_HouseholdCreationVisualState state) => switch (state) {
  _HouseholdCreationVisualState.recoverable ||
  _HouseholdCreationVisualState.offline => Icons.refresh_rounded,
  _HouseholdCreationVisualState.blocking ||
  _HouseholdCreationVisualState.permissionDenied => Icons.arrow_back_rounded,
  _HouseholdCreationVisualState.sessionExpired => Icons.login_rounded,
  _ => Icons.arrow_forward_rounded,
};
