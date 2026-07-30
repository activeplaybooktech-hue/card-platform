import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/passkey_verification/application/passkey_verification_controller.dart';
import 'package:family_mobile/features/identity/passkey_verification/domain/passkey_verification.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class _PasskeyVisualTokens {
  static const double overlineSize = 12;
  static const double titleSize = 30;
  static const double bodySize = 12;
  static const double guideStepSize = 34;
  static const double guideTitleSize = 13;
  static const double guideNoteSize = 11;
  static const double guideMinimumHeight = 122;
  static const double statusIconSize = 42;
  static const double surfaceRadius = 24;
  static const double primaryHeight = 54;
  static const EdgeInsets surfacePadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 16,
  );
}

final class PasskeyVerificationScreen extends ConsumerStatefulWidget {
  const PasskeyVerificationScreen({
    required this.challenge,
    required this.onBack,
    required this.onHelp,
    required this.onUseAlternative,
    required this.onVerified,
    super.key,
  });

  final AdultAuthChallengeAcknowledgement challenge;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onUseAlternative;
  final ValueChanged<AdultAuthSessionResult> onVerified;

  @override
  ConsumerState<PasskeyVerificationScreen> createState() =>
      _PasskeyVerificationScreenState();
}

final class _PasskeyVerificationScreenState
    extends ConsumerState<PasskeyVerificationScreen> {
  @override
  void initState() {
    super.initState();
    _scheduleBegin(widget.challenge);
  }

  @override
  void didUpdateWidget(covariant PasskeyVerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.challengeId != widget.challenge.challengeId) {
      _scheduleBegin(widget.challenge);
    }
  }

  void _scheduleBegin(AdultAuthChallengeAcknowledgement challenge) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.challenge.challengeId != challenge.challengeId) {
        return;
      }
      ref.read(passkeyVerificationControllerProvider.notifier).begin(challenge);
    });
  }

  @override
  Widget build(BuildContext context) {
    final PasskeyVerificationModel model = ref.watch(
      passkeyVerificationControllerProvider,
    );
    return PasskeyVerificationView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: () => _handlePrimary(model),
      onSecondary: () => _handleSecondary(model),
    );
  }

  Future<void> _handlePrimary(PasskeyVerificationModel model) async {
    switch (model.screenState) {
      case ApScreenContent<PasskeyVerificationContent>(
        value: PasskeyVerificationSucceeded(session: final session),
      ):
        widget.onVerified(session);
        return;
      case ApScreenBlockingError<PasskeyVerificationContent>():
        widget.onUseAlternative();
        return;
      case ApScreenSessionExpired<PasskeyVerificationContent>():
        widget.onBack();
        return;
      case ApScreenLoading<PasskeyVerificationContent>():
        return;
      case ApScreenInitial<PasskeyVerificationContent>() ||
          ApScreenContent<PasskeyVerificationContent>(
            value: PasskeyVerificationConfirmation(),
          ) ||
          ApScreenOfflineWithCache<PasskeyVerificationContent>() ||
          ApScreenOfflineWithoutCache<PasskeyVerificationContent>() ||
          ApScreenRecoverableError<PasskeyVerificationContent>() ||
          ApScreenPermissionRequired<PasskeyVerificationContent>() ||
          ApScreenPermissionDenied<PasskeyVerificationContent>() ||
          ApScreenEmpty<PasskeyVerificationContent>() ||
          ApScreenReadOnly<PasskeyVerificationContent>():
        await ref.read(passkeyVerificationControllerProvider.notifier).verify();
        return;
    }
  }

  void _handleSecondary(PasskeyVerificationModel model) {
    switch (model.screenState) {
      case ApScreenInitial<PasskeyVerificationContent>() ||
          ApScreenRecoverableError<PasskeyVerificationContent>() ||
          ApScreenBlockingError<PasskeyVerificationContent>() ||
          ApScreenOfflineWithCache<PasskeyVerificationContent>() ||
          ApScreenOfflineWithoutCache<PasskeyVerificationContent>() ||
          ApScreenPermissionDenied<PasskeyVerificationContent>():
        widget.onUseAlternative();
        return;
      case ApScreenLoading<PasskeyVerificationContent>():
        ref.read(passkeyVerificationControllerProvider.notifier).cancel();
        widget.onBack();
        return;
      case ApScreenContent<PasskeyVerificationContent>() ||
          ApScreenPermissionRequired<PasskeyVerificationContent>() ||
          ApScreenSessionExpired<PasskeyVerificationContent>() ||
          ApScreenEmpty<PasskeyVerificationContent>() ||
          ApScreenReadOnly<PasskeyVerificationContent>():
        widget.onBack();
        return;
    }
  }
}

final class PasskeyVerificationView extends StatelessWidget {
  const PasskeyVerificationView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final PasskeyVerificationModel model;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _PasskeyPresentation presentation = _presentationFor(
      copy,
      model.screenState,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
      largeText: MediaQuery.textScalerOf(context).scale(1) >= 1.7,
    );
    return ApTrustIdentityShell(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size window = MediaQuery.sizeOf(context);
          final bool useSideBySide =
              constraints.maxWidth >= ApBreakpoints.medium &&
              window.height <= 900;
          final Widget hero = _PasskeyDeviceHero(
            semanticLabel: copy.passkeyHeroLabel,
            tone: presentation.tone,
            expanded: constraints.maxWidth >= ApBreakpoints.compact,
          );
          final Widget details = _PasskeyDetails(
            state: model.screenState,
            presentation: presentation,
            guideSemanticLabel: copy.passkeyGuideLabel,
            onPrimary: onPrimary,
            onSecondary: onSecondary,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ApTrustVerificationHeader(
                backSemanticLabel: copy.passkeyBackAction,
                logoSemanticLabel: copy.logoSemanticLabel,
                helpLabel: copy.passkeyHelpAction,
                onBack: onBack,
                onHelp: onHelp,
              ),
              if (useSideBySide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(child: hero),
                    const SizedBox(width: ApSpacing.groupLarge),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: ApLayoutTokens.readableMaxWidth,
                        ),
                        child: details,
                      ),
                    ),
                  ],
                )
              else ...<Widget>[
                hero,
                Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: ApLayoutTokens.readableMaxWidth,
                    ),
                    child: details,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

final class _PasskeyDetails extends StatelessWidget {
  const _PasskeyDetails({
    required this.state,
    required this.presentation,
    required this.guideSemanticLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final ApScreenState<PasskeyVerificationContent> state;
  final _PasskeyPresentation presentation;
  final String guideSemanticLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ApStateTransition(
        duration: ApMotionTokens.micro,
        child: _PasskeyCopy(
          key: ValueKey<_PasskeyTone>(presentation.tone),
          overline: presentation.overline,
          title: presentation.title,
          message: presentation.message,
        ),
      ),
      const SizedBox(height: ApLayoutTokens.compactVerticalPadding),
      ApStateView<PasskeyVerificationContent>.custom(
        state: state,
        customBuilder:
            (
              BuildContext context,
              ApScreenState<PasskeyVerificationContent> currentState,
            ) => ApStateTransition(
              duration: ApMotionTokens.micro,
              child: presentation.showGuide
                  ? _PasskeyGuideCard(
                      key: ValueKey<String>(
                        'passkey-guide-${presentation.tone.name}',
                      ),
                      semanticLabel: guideSemanticLabel,
                      firstTitle: presentation.firstTitle!,
                      firstNote: presentation.firstNote!,
                      secondTitle: presentation.secondTitle!,
                      secondNote: presentation.secondNote!,
                      tone: presentation.tone,
                    )
                  : _PasskeyStatusCard(
                      key: ValueKey<String>(
                        'passkey-status-${presentation.tone.name}',
                      ),
                      title: presentation.statusTitle!,
                      note: presentation.statusNote!,
                      tone: presentation.tone,
                    ),
            ),
      ),
      SizedBox(height: ApSpacing.cardSmall - (ApSpacing.cardSmall / 8)),
      ApPrimaryButton(
        label: presentation.primaryLabel,
        loading: presentation.loading,
        loadingSemanticLabel: presentation.primaryLabel,
        trailingIcon: presentation.loading ? null : Icons.arrow_forward_rounded,
        minimumHeight: _PasskeyVisualTokens.primaryHeight,
        onPressed: presentation.loading ? null : onPrimary,
      ),
      const SizedBox(height: 2),
      ApTertiaryButton(
        label: presentation.secondaryLabel,
        onPressed: onSecondary,
      ),
    ],
  );
}

final class _PasskeyCopy extends StatelessWidget {
  const _PasskeyCopy({
    required this.overline,
    required this.title,
    required this.message,
    super.key,
  });

  final String overline;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Column(
      children: <Widget>[
        Text(
          overline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.navy,
            fontSize: _PasskeyVisualTokens.overlineSize,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: _PasskeyVisualTokens.titleSize,
              height: 1.2,
              letterSpacing: -0.75,
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ApColorTokens.softInk,
            fontSize: _PasskeyVisualTokens.bodySize,
            height: 1.8,
          ),
        ),
      ],
    ),
  );
}

final class _PasskeyGuideCard extends StatelessWidget {
  const _PasskeyGuideCard({
    required this.semanticLabel,
    required this.firstTitle,
    required this.firstNote,
    required this.secondTitle,
    required this.secondNote,
    required this.tone,
    super.key,
  });

  final String semanticLabel;
  final String firstTitle;
  final String firstNote;
  final String secondTitle;
  final String secondNote;
  final _PasskeyTone tone;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label:
        '$semanticLabel. $firstTitle. $firstNote. '
        '$secondTitle. $secondNote',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: _surfaceDecoration(tone),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _PasskeyVisualTokens.guideMinimumHeight,
          ),
          child: Padding(
            padding: _PasskeyVisualTokens.surfacePadding,
            child: Column(
              children: <Widget>[
                _PasskeyGuideRow(
                  number: '1',
                  title: firstTitle,
                  note: firstNote,
                  tone: tone,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 1,
                    height: ApSpacing.cardSmall * 0.75,
                    margin: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
                    color: ApColorTokens.border,
                  ),
                ),
                _PasskeyGuideRow(
                  number: '2',
                  title: secondTitle,
                  note: secondNote,
                  tone: tone,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

final class _PasskeyGuideRow extends StatelessWidget {
  const _PasskeyGuideRow({
    required this.number,
    required this.title,
    required this.note,
    required this.tone,
  });

  final String number;
  final String title;
  final String note;
  final _PasskeyTone tone;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      Container(
        width: _PasskeyVisualTokens.guideStepSize,
        height: _PasskeyVisualTokens.guideStepSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _toneColor(tone).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          number,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: _toneForeground(tone),
            fontSize: _PasskeyVisualTokens.guideTitleSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: ApColorTokens.ink,
                fontSize: _PasskeyVisualTokens.guideTitleSize,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              note,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ApColorTokens.softInk,
                fontSize: _PasskeyVisualTokens.guideNoteSize,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

final class _PasskeyStatusCard extends StatelessWidget {
  const _PasskeyStatusCard({
    required this.title,
    required this.note,
    required this.tone,
    super.key,
  });

  final String title;
  final String note;
  final _PasskeyTone tone;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: '$title. $note',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: _surfaceDecoration(tone),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 92),
          child: Padding(
            padding: _PasskeyVisualTokens.surfacePadding,
            child: Row(
              children: <Widget>[
                Container(
                  width: _PasskeyVisualTokens.statusIconSize,
                  height: _PasskeyVisualTokens.statusIconSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _toneColor(tone).withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(ApRadius.input),
                  ),
                  child: tone == _PasskeyTone.loading
                      ? SizedBox.square(
                          dimension: ApComponentTokens.progressSize,
                          child: CircularProgressIndicator(
                            color: ApColorTokens.teal,
                            strokeWidth: ApComponentTokens.progressStroke,
                          ),
                        )
                      : Icon(
                          _toneIcon(tone),
                          color: _toneForeground(tone),
                          size: ApComponentTokens.progressSize,
                        ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: ApColorTokens.ink,
                          fontSize: _PasskeyVisualTokens.guideTitleSize,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        note,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
                          fontSize: _PasskeyVisualTokens.guideNoteSize,
                          height: 1.45,
                        ),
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

final class _PasskeyDeviceHero extends StatelessWidget {
  const _PasskeyDeviceHero({
    required this.semanticLabel,
    required this.tone,
    required this.expanded,
  });

  final String semanticLabel;
  final _PasskeyTone tone;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final double height = largeText
        ? (expanded ? 240 : 172)
        : (expanded ? 300 : 238);
    final double deviceScale = largeText
        ? (expanded ? 0.86 : 0.64)
        : (expanded ? 1 : 0.84);
    final double backgroundDiameter = largeText ? 164 : (expanded ? 262 : 216);
    final double primaryOrbitWidth = largeText
        ? 186
        : tone == _PasskeyTone.blocking || tone == _PasskeyTone.denied
        ? 172
        : 246;
    final double primaryOrbitHeight = largeText
        ? 86
        : tone == _PasskeyTone.blocking || tone == _PasskeyTone.denied
        ? 172
        : 112;
    final double secondaryOrbitDiameter = largeText ? 148 : 198;
    final Offset badgeOffset = largeText
        ? Offset(expanded ? 69 : 55, expanded ? 50 : 39)
        : Offset(expanded ? 79 : 66, expanded ? 57 : 51);
    final Color accent = _toneColor(tone);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          key: const ValueKey<String>('passkey-device-hero'),
          height: height,
          child: Center(
            child: SizedBox(
              width: 330,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: backgroundDiameter,
                    height: backgroundDiameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          ApColorTokens.surface,
                          ApColorTokens.teal.withValues(alpha: 0.09),
                          ApColorTokens.teal.withValues(alpha: 0),
                        ],
                        stops: const <double>[0, 0.52, 1],
                      ),
                    ),
                  ),
                  ApMotionTransform(
                    offset: tone == _PasskeyTone.offline
                        ? const Offset(0, 0.04)
                        : Offset.zero,
                    turns: switch (tone) {
                      _PasskeyTone.blocking || _PasskeyTone.denied => 0.125,
                      _PasskeyTone.loading => -0.03,
                      _ => -0.035,
                    },
                    duration: ApMotionTokens.component,
                    child: Container(
                      width: primaryOrbitWidth,
                      height: primaryOrbitHeight,
                      decoration: BoxDecoration(
                        borderRadius:
                            tone == _PasskeyTone.blocking ||
                                tone == _PasskeyTone.denied
                            ? BorderRadius.circular(ApRadius.stage)
                            : BorderRadius.circular(ApRadius.card * 2),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.32),
                          width: tone == _PasskeyTone.success ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                  ApMotionTransform(
                    offset: Offset.zero,
                    turns: tone == _PasskeyTone.loading ? 0.08 : 0.04,
                    duration: ApMotionTokens.component,
                    child: Container(
                      width: secondaryOrbitDiameter,
                      height: secondaryOrbitDiameter,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: deviceScale,
                    child: const _PasskeyDevice(),
                  ),
                  Positioned(
                    left: expanded ? 53 : 38,
                    top: expanded ? 54 : 63,
                    child: _PasskeySpark(color: ApColorTokens.purple),
                  ),
                  Positioned(
                    right: expanded ? 52 : 36,
                    bottom: expanded ? 47 : 53,
                    child: _PasskeySpark(color: ApColorTokens.orange),
                  ),
                  Transform.translate(
                    offset: badgeOffset,
                    child: _PasskeyStatusBadge(tone: tone),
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

final class _PasskeyDevice extends StatelessWidget {
  const _PasskeyDevice();

  @override
  Widget build(BuildContext context) => Container(
    width: 142,
    height: 206,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(ApRadius.stage),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          ApColorTokens.navy,
          Color.lerp(ApColorTokens.navy, ApColorTokens.blue, 0.48)!,
          ApColorTokens.blue,
        ],
      ),
      border: Border.all(color: ApColorTokens.surface.withValues(alpha: 0.38)),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.navy.withValues(alpha: 0.24),
          blurRadius: ApSpacing.groupLarge,
          offset: Offset(0, ApSpacing.cardLarge),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Positioned(
          top: ApSpacing.cardSmall * 0.75,
          child: Container(
            width: ApSpacing.groupSmall,
            height: ApSpacing.cardSmall / 4,
            decoration: BoxDecoration(
              color: ApColorTokens.surface.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(ApRadius.button),
            ),
          ),
        ),
        Positioned(
          bottom: ApSpacing.cardSmall / 2,
          child: Container(
            width: ApSpacing.groupSmall,
            height: ApSpacing.cardSmall / 4,
            decoration: BoxDecoration(
              color: ApColorTokens.surface.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(ApRadius.button),
            ),
          ),
        ),
        Container(
          margin: EdgeInsets.fromLTRB(
            ApSpacing.cardSmall * 0.75,
            ApSpacing.cardLarge,
            ApSpacing.cardSmall * 0.75,
            ApSpacing.groupSmall,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ApRadius.card),
            border: Border.all(
              color: ApColorTokens.surface.withValues(alpha: 0.18),
            ),
          ),
        ),
        const Positioned(top: 70, child: _PasskeyKeyhole()),
        const Positioned(top: 132, child: _PasskeySignal()),
      ],
    ),
  );
}

final class _PasskeyKeyhole extends StatelessWidget {
  const _PasskeyKeyhole();

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: ApColorTokens.surface, width: 2),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.teal.withValues(alpha: 0.18),
          spreadRadius: ApSpacing.cardSmall / 2,
        ),
      ],
    ),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: ApSpacing.cardSmall * 0.75,
            height: ApSpacing.cardSmall * 0.75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ApColorTokens.surface, width: 2),
            ),
          ),
          Container(
            width: ApSpacing.cardSmall / 4,
            height: ApSpacing.cardSmall * 0.75,
            decoration: BoxDecoration(
              color: ApColorTokens.surface,
              borderRadius: BorderRadius.circular(ApRadius.button),
            ),
          ),
        ],
      ),
    ),
  );
}

final class _PasskeySignal extends StatelessWidget {
  const _PasskeySignal();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 76,
    height: 34,
    child: Stack(
      alignment: Alignment.topCenter,
      children: List<Widget>.generate(3, (int index) {
        final double width = 32 + (index * 20);
        return Positioned(
          top: index * 4,
          child: Container(
            width: width,
            height: 14 + (index * 7),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: ApColorTokens.surface.withValues(
                    alpha: 0.52 - (index * 0.12),
                  ),
                ),
                right: BorderSide(
                  color: ApColorTokens.surface.withValues(
                    alpha: 0.52 - (index * 0.12),
                  ),
                ),
                bottom: BorderSide(
                  color: ApColorTokens.surface.withValues(
                    alpha: 0.52 - (index * 0.12),
                  ),
                ),
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(ApRadius.card),
                bottomRight: Radius.circular(ApRadius.card),
              ),
            ),
          ),
        );
      }),
    ),
  );
}

final class _PasskeyStatusBadge extends StatelessWidget {
  const _PasskeyStatusBadge({required this.tone});

  final _PasskeyTone tone;

  @override
  Widget build(BuildContext context) => Container(
    width: _PasskeyVisualTokens.statusIconSize,
    height: _PasskeyVisualTokens.statusIconSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: _toneColor(tone),
      shape: BoxShape.circle,
      border: Border.all(color: ApColorTokens.surface, width: 5),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.ink.withValues(alpha: 0.16),
          blurRadius: ApSpacing.mobileMargin,
          offset: Offset(0, ApSpacing.cardSmall / 2),
        ),
      ],
    ),
    child: tone == _PasskeyTone.loading
        ? SizedBox.square(
            dimension: ApComponentTokens.progressSize,
            child: CircularProgressIndicator(
              color: ApColorTokens.surface,
              strokeWidth: ApComponentTokens.progressStroke,
            ),
          )
        : Icon(
            _toneIcon(tone),
            color: tone == _PasskeyTone.warning || tone == _PasskeyTone.offline
                ? ApColorTokens.navy
                : ApColorTokens.surface,
            size: ApComponentTokens.progressSize,
          ),
  );
}

final class _PasskeySpark extends StatelessWidget {
  const _PasskeySpark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: math.pi / 4,
    child: Container(
      width: ApSpacing.cardSmall * 0.56,
      height: ApSpacing.cardSmall * 0.56,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(ApRadius.button / 8),
      ),
    ),
  );
}

enum _PasskeyTone {
  normal,
  loading,
  success,
  warning,
  blocking,
  offline,
  permission,
  denied,
  expired,
  confirmation,
}

final class _PasskeyPresentation {
  const _PasskeyPresentation({
    required this.tone,
    required this.overline,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.showGuide,
    required this.loading,
    this.firstTitle,
    this.firstNote,
    this.secondTitle,
    this.secondNote,
    this.statusTitle,
    this.statusNote,
  });

  final _PasskeyTone tone;
  final String overline;
  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final bool showGuide;
  final bool loading;
  final String? firstTitle;
  final String? firstNote;
  final String? secondTitle;
  final String? secondNote;
  final String? statusTitle;
  final String? statusNote;
}

_PasskeyPresentation _presentationFor(
  AppLocalizations copy,
  ApScreenState<PasskeyVerificationContent> state, {
  required bool reducedMotion,
  required bool largeText,
}) => switch (state) {
  ApScreenInitial<PasskeyVerificationContent>() => _PasskeyPresentation(
    tone: _PasskeyTone.normal,
    overline: copy.passkeyDefaultOverline,
    title: copy.passkeyDefaultTitle,
    message: reducedMotion
        ? copy.passkeyReducedMotionMessage
        : largeText
        ? copy.passkeyLargeTextMessage
        : copy.passkeyDefaultMessage,
    primaryLabel: copy.passkeyContinueAction,
    secondaryLabel: copy.passkeyAlternativeAction,
    showGuide: true,
    loading: false,
    firstTitle: copy.passkeyDefaultFirstStep,
    firstNote: copy.passkeyDefaultFirstNote,
    secondTitle: copy.passkeyDefaultSecondStep,
    secondNote: copy.passkeyDefaultSecondNote,
  ),
  ApScreenLoading<PasskeyVerificationContent>() => _PasskeyPresentation(
    tone: _PasskeyTone.loading,
    overline: copy.passkeyLoadingOverline,
    title: copy.passkeyLoadingTitle,
    message: copy.passkeyLoadingMessage,
    primaryLabel: copy.passkeyLoadingAction,
    secondaryLabel: copy.passkeyCancelAction,
    showGuide: false,
    loading: true,
    statusTitle: copy.passkeyLoadingStatus,
    statusNote: copy.passkeyLoadingNote,
  ),
  ApScreenContent<PasskeyVerificationContent>(
    value: PasskeyVerificationSucceeded(),
  ) =>
    _PasskeyPresentation(
      tone: _PasskeyTone.success,
      overline: copy.passkeySuccessOverline,
      title: copy.passkeySuccessTitle,
      message: copy.passkeySuccessMessage,
      primaryLabel: copy.passkeySuccessAction,
      secondaryLabel: copy.passkeyBackAction,
      showGuide: false,
      loading: false,
      statusTitle: copy.passkeySuccessStatus,
      statusNote: copy.passkeySuccessNote,
    ),
  ApScreenContent<PasskeyVerificationContent>(
    value: PasskeyVerificationConfirmation(),
  ) =>
    _PasskeyPresentation(
      tone: _PasskeyTone.confirmation,
      overline: copy.passkeyConfirmationOverline,
      title: copy.passkeyConfirmationTitle,
      message: copy.passkeyConfirmationMessage,
      primaryLabel: copy.passkeyConfirmAction,
      secondaryLabel: copy.passkeyBackAction,
      showGuide: true,
      loading: false,
      firstTitle: copy.passkeyConfirmationFirstStep,
      firstNote: copy.passkeyConfirmationFirstNote,
      secondTitle: copy.passkeyConfirmationSecondStep,
      secondNote: copy.passkeyConfirmationSecondNote,
    ),
  ApScreenRecoverableError<PasskeyVerificationContent>() =>
    _PasskeyPresentation(
      tone: _PasskeyTone.warning,
      overline: copy.passkeyRecoverableOverline,
      title: copy.passkeyRecoverableTitle,
      message: copy.passkeyRecoverableMessage,
      primaryLabel: copy.passkeyRetryAction,
      secondaryLabel: copy.passkeyAlternativeAction,
      showGuide: false,
      loading: false,
      statusTitle: copy.passkeyRecoverableStatus,
      statusNote: copy.passkeyRecoverableNote,
    ),
  ApScreenBlockingError<PasskeyVerificationContent>() => _PasskeyPresentation(
    tone: _PasskeyTone.blocking,
    overline: copy.passkeyBlockingOverline,
    title: copy.passkeyBlockingTitle,
    message: copy.passkeyBlockingMessage,
    primaryLabel: copy.passkeyAlternativeAction,
    secondaryLabel: copy.passkeyBackAction,
    showGuide: false,
    loading: false,
    statusTitle: copy.passkeyBlockingStatus,
    statusNote: copy.passkeyBlockingNote,
  ),
  ApScreenOfflineWithCache<PasskeyVerificationContent>() ||
  ApScreenOfflineWithoutCache<PasskeyVerificationContent>() =>
    _PasskeyPresentation(
      tone: _PasskeyTone.offline,
      overline: copy.passkeyOfflineOverline,
      title: copy.passkeyOfflineTitle,
      message: copy.passkeyOfflineMessage,
      primaryLabel: copy.passkeyReconnectAction,
      secondaryLabel: copy.passkeyAlternativeAction,
      showGuide: false,
      loading: false,
      statusTitle: copy.passkeyOfflineStatus,
      statusNote: copy.passkeyOfflineNote,
    ),
  ApScreenPermissionRequired<PasskeyVerificationContent>() =>
    _PasskeyPresentation(
      tone: _PasskeyTone.permission,
      overline: copy.passkeyPermissionOverline,
      title: copy.passkeyPermissionTitle,
      message: copy.passkeyPermissionMessage,
      primaryLabel: copy.passkeyOpenAction,
      secondaryLabel: copy.passkeyLaterAction,
      showGuide: true,
      loading: false,
      firstTitle: copy.passkeyPermissionFirstStep,
      firstNote: copy.passkeyPermissionFirstNote,
      secondTitle: copy.passkeyPermissionSecondStep,
      secondNote: copy.passkeyPermissionSecondNote,
    ),
  ApScreenPermissionDenied<PasskeyVerificationContent>() =>
    _PasskeyPresentation(
      tone: _PasskeyTone.denied,
      overline: copy.passkeyDeniedOverline,
      title: copy.passkeyDeniedTitle,
      message: copy.passkeyDeniedMessage,
      primaryLabel: copy.passkeyRetryAction,
      secondaryLabel: copy.passkeyAlternativeAction,
      showGuide: false,
      loading: false,
      statusTitle: copy.passkeyDeniedStatus,
      statusNote: copy.passkeyDeniedNote,
    ),
  ApScreenSessionExpired<PasskeyVerificationContent>() => _PasskeyPresentation(
    tone: _PasskeyTone.expired,
    overline: copy.passkeyExpiredOverline,
    title: copy.passkeyExpiredTitle,
    message: copy.passkeyExpiredMessage,
    primaryLabel: copy.passkeySignInAgainAction,
    secondaryLabel: copy.passkeyBackAction,
    showGuide: false,
    loading: false,
    statusTitle: copy.passkeyExpiredStatus,
    statusNote: copy.passkeyExpiredNote,
  ),
  ApScreenEmpty<PasskeyVerificationContent>() ||
  ApScreenReadOnly<PasskeyVerificationContent>() => _PasskeyPresentation(
    tone: _PasskeyTone.blocking,
    overline: copy.passkeyBlockingOverline,
    title: copy.passkeyBlockingTitle,
    message: copy.passkeyBlockingMessage,
    primaryLabel: copy.passkeyAlternativeAction,
    secondaryLabel: copy.passkeyBackAction,
    showGuide: false,
    loading: false,
    statusTitle: copy.passkeyBlockingStatus,
    statusNote: copy.passkeyBlockingNote,
  ),
};

BoxDecoration _surfaceDecoration(_PasskeyTone tone) => BoxDecoration(
  color: switch (tone) {
    _PasskeyTone.success => const Color(0xFFF8FFFE),
    _PasskeyTone.warning || _PasskeyTone.offline => const Color(0xFFFFFBF2),
    _PasskeyTone.blocking || _PasskeyTone.denied => const Color(0xFFFFF8F7),
    _PasskeyTone.expired => const Color(0xFFF8FAFC),
    _PasskeyTone.confirmation => const Color(0xFFFBFFFE),
    _ => ApColorTokens.surface,
  },
  borderRadius: BorderRadius.circular(_PasskeyVisualTokens.surfaceRadius),
  border: Border.all(
    color: switch (tone) {
      _PasskeyTone.success => ApColorTokens.teal.withValues(alpha: 0.28),
      _PasskeyTone.warning ||
      _PasskeyTone.offline => ApColorTokens.orange.withValues(alpha: 0.34),
      _PasskeyTone.blocking ||
      _PasskeyTone.denied => ApColorTokens.coral.withValues(alpha: 0.30),
      _PasskeyTone.permission => ApColorTokens.blue.withValues(alpha: 0.24),
      _PasskeyTone.confirmation => ApColorTokens.teal.withValues(alpha: 0.30),
      _ => ApColorTokens.border,
    },
  ),
  boxShadow: <BoxShadow>[
    BoxShadow(
      color: ApColorTokens.ink.withValues(alpha: 0.07),
      blurRadius: ApSpacing.groupLarge,
      offset: Offset(0, ApSpacing.cardSmall * 0.875),
    ),
  ],
);

Color _toneColor(_PasskeyTone tone) => switch (tone) {
  _PasskeyTone.warning || _PasskeyTone.offline => ApColorTokens.orange,
  _PasskeyTone.blocking || _PasskeyTone.denied => ApColorTokens.coral,
  _PasskeyTone.permission => ApColorTokens.blue,
  _PasskeyTone.expired => ApColorTokens.softInk,
  _ => ApColorTokens.teal,
};

Color _toneForeground(_PasskeyTone tone) => switch (tone) {
  _PasskeyTone.warning || _PasskeyTone.offline => Color.lerp(
    ApColorTokens.navy,
    ApColorTokens.orange,
    0.35,
  )!,
  _PasskeyTone.blocking || _PasskeyTone.denied => Color.lerp(
    ApColorTokens.navy,
    ApColorTokens.coral,
    0.58,
  )!,
  _PasskeyTone.permission => Color.lerp(
    ApColorTokens.navy,
    ApColorTokens.blue,
    0.62,
  )!,
  _PasskeyTone.expired => ApColorTokens.navy,
  _ => Color.lerp(ApColorTokens.navy, ApColorTokens.teal, 0.7)!,
};

IconData _toneIcon(_PasskeyTone tone) => switch (tone) {
  _PasskeyTone.warning => Icons.refresh_rounded,
  _PasskeyTone.blocking || _PasskeyTone.denied => Icons.priority_high_rounded,
  _PasskeyTone.offline => Icons.wifi_off_rounded,
  _PasskeyTone.permission => Icons.info_outline_rounded,
  _PasskeyTone.expired => Icons.schedule_rounded,
  _ => Icons.check_rounded,
};
