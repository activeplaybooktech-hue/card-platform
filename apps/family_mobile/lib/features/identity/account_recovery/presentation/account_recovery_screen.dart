import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/account_recovery/application/account_recovery_controller.dart';
import 'package:family_mobile/features/identity/account_recovery/domain/account_recovery.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AccountRecoveryScreen extends ConsumerStatefulWidget {
  const AccountRecoveryScreen({
    required this.subject,
    required this.onBack,
    required this.onHelp,
    required this.onChallengeReady,
    required this.onCompleted,
    this.verificationReceipt,
    super.key,
  });

  final String subject;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final ValueChanged<AdultAuthChallengeAcknowledgement> onChallengeReady;
  final ValueChanged<AdultAuthSessionResult> onCompleted;
  final AccountRecoveryVerificationReceipt? verificationReceipt;

  @override
  ConsumerState<AccountRecoveryScreen> createState() =>
      _AccountRecoveryScreenState();
}

final class _AccountRecoveryScreenState
    extends ConsumerState<AccountRecoveryScreen> {
  @override
  void initState() {
    super.initState();
    _scheduleEntry();
  }

  @override
  void didUpdateWidget(covariant AccountRecoveryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subject != widget.subject ||
        oldWidget.verificationReceipt?.challenge.challengeId !=
            widget.verificationReceipt?.challenge.challengeId) {
      _scheduleEntry();
    }
  }

  void _scheduleEntry() {
    final AccountRecoveryVerificationReceipt? receipt =
        widget.verificationReceipt;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        return;
      }
      final AccountRecoveryController controller = ref.read(
        accountRecoveryControllerProvider.notifier,
      );
      if (receipt == null) {
        controller.begin(subject: widget.subject);
        return;
      }
      await controller.complete(receipt);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AccountRecoveryModel model = ref.watch(
      accountRecoveryControllerProvider,
    );
    return AccountRecoveryView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: () => _handlePrimary(model),
      onSecondary: () => _handleSecondary(model),
    );
  }

  Future<void> _handlePrimary(AccountRecoveryModel model) async {
    switch (model.screenState) {
      case ApScreenInitial<AccountRecoveryContent>():
        ref.read(accountRecoveryControllerProvider.notifier).showConfirmation();
        return;
      case ApScreenContent<AccountRecoveryContent>(
        value: AccountRecoveryConfirmation(),
      ):
        await _handleResult(
          ref
              .read(accountRecoveryControllerProvider.notifier)
              .requestPrimaryChallenge(),
        );
        return;
      case ApScreenContent<AccountRecoveryContent>(
        value: AccountRecoverySucceeded(session: final session),
      ):
        widget.onCompleted(session);
        return;
      case ApScreenRecoverableError<AccountRecoveryContent>() ||
          ApScreenOfflineWithCache<AccountRecoveryContent>() ||
          ApScreenOfflineWithoutCache<AccountRecoveryContent>():
        await _handleResult(
          ref.read(accountRecoveryControllerProvider.notifier).retry(),
        );
        return;
      case ApScreenBlockingError<AccountRecoveryContent>() ||
          ApScreenReadOnly<AccountRecoveryContent>() ||
          ApScreenPermissionRequired<AccountRecoveryContent>() ||
          ApScreenPermissionDenied<AccountRecoveryContent>() ||
          ApScreenSessionExpired<AccountRecoveryContent>() ||
          ApScreenEmpty<AccountRecoveryContent>():
        widget.onBack();
        return;
      case ApScreenLoading<AccountRecoveryContent>():
        return;
    }
  }

  void _handleSecondary(AccountRecoveryModel model) {
    switch (model.screenState) {
      case ApScreenContent<AccountRecoveryContent>(
            value: AccountRecoverySucceeded(),
          ) ||
          ApScreenBlockingError<AccountRecoveryContent>() ||
          ApScreenReadOnly<AccountRecoveryContent>() ||
          ApScreenPermissionRequired<AccountRecoveryContent>() ||
          ApScreenPermissionDenied<AccountRecoveryContent>():
        widget.onHelp();
        return;
      case ApScreenLoading<AccountRecoveryContent>():
        ref.read(accountRecoveryControllerProvider.notifier).cancel();
        widget.onBack();
        return;
      case ApScreenInitial<AccountRecoveryContent>() ||
          ApScreenContent<AccountRecoveryContent>() ||
          ApScreenRecoverableError<AccountRecoveryContent>() ||
          ApScreenOfflineWithCache<AccountRecoveryContent>() ||
          ApScreenOfflineWithoutCache<AccountRecoveryContent>() ||
          ApScreenSessionExpired<AccountRecoveryContent>() ||
          ApScreenEmpty<AccountRecoveryContent>():
        widget.onBack();
        return;
    }
  }

  Future<void> _handleResult(
    Future<AccountRecoveryActionResult?> pending,
  ) async {
    final AccountRecoveryActionResult? result = await pending;
    if (!mounted) {
      return;
    }
    switch (result) {
      case AccountRecoveryChallengeReady(challenge: final challenge):
        widget.onChallengeReady(challenge);
        return;
      case AccountRecoveryCompleted(session: final session):
        widget.onCompleted(session);
        return;
      case null:
        return;
    }
  }
}

final class AccountRecoveryView extends StatelessWidget {
  const AccountRecoveryView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final AccountRecoveryModel model;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final _RecoveryPresentation presentation = _presentationFor(
      copy,
      model.screenState,
      reducedMotion: reducedMotion,
      largeText: largeText,
    );
    return ApTrustIdentityShell(
      child: ApStateView<AccountRecoveryContent>.custom(
        state: model.screenState,
        customBuilder:
            (
              BuildContext context,
              ApScreenState<AccountRecoveryContent> state,
            ) => LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Size window = MediaQuery.sizeOf(context);
                final bool sideBySide =
                    constraints.maxWidth >= ApBreakpoints.medium &&
                    window.height <= 900;
                final Widget hero = _SafeReturnPathHero(
                  semanticLabel: presentation.heroLabel,
                  tone: presentation.tone,
                  expanded: constraints.maxWidth >= ApBreakpoints.compact,
                );
                final Widget details = _RecoveryDetails(
                  presentation: presentation,
                  onPrimary: onPrimary,
                  onSecondary: onSecondary,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ApTrustRecoveryHeader(
                      backSemanticLabel: copy.accountRecoveryBackAction,
                      logoSemanticLabel: copy.logoSemanticLabel,
                      helpLabel: copy.accountRecoveryHelpAction,
                      onBack: onBack,
                      onHelp: onHelp,
                    ),
                    SizedBox(height: sideBySide ? ApSpacing.groupSmall : 8),
                    if (sideBySide)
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
      ),
    );
  }
}

final class _RecoveryDetails extends StatelessWidget {
  const _RecoveryDetails({
    required this.presentation,
    required this.onPrimary,
    required this.onSecondary,
  });

  final _RecoveryPresentation presentation;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ApStateTransition(
        duration: ApMotionTokens.micro,
        child: ApTrustIdentityCopy(
          key: ValueKey<_RecoveryTone>(presentation.tone),
          overline: presentation.overline,
          title: presentation.title,
          message: presentation.message,
        ),
      ),
      const SizedBox(height: ApSpacing.ctaGap),
      ApStateTransition(
        duration: ApMotionTokens.micro,
        child: _RecoveryAssurance(
          key: ValueKey<String>(presentation.assuranceTitle),
          presentation: presentation,
        ),
      ),
      const SizedBox(height: ApSpacing.ctaGap),
      ApPrimaryButton(
        label: presentation.primaryLabel,
        loading: presentation.loading,
        loadingSemanticLabel: presentation.primaryLabel,
        onPressed: presentation.loading ? null : onPrimary,
      ),
      const SizedBox(height: 4),
      ApTertiaryButton(
        label: presentation.secondaryLabel,
        onPressed: onSecondary,
      ),
      Text(
        presentation.footnote,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
      ),
    ],
  );
}

final class _RecoveryAssurance extends StatelessWidget {
  const _RecoveryAssurance({required this.presentation, super.key});

  final _RecoveryPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final Color accent = _accentFor(presentation.tone);
    return Semantics(
      container: true,
      liveRegion: presentation.announce,
      label:
          '${presentation.assuranceLabel}. '
          '${presentation.assuranceTitle}. '
          '${presentation.assuranceMessage}',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ApColorTokens.surface,
            borderRadius: BorderRadius.circular(ApRadius.card),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApSpacing.cardSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: ApComponentTokens.stateIconSize,
                  height: ApComponentTokens.stateIconSize,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(ApRadius.button),
                  ),
                  child: Icon(
                    _iconFor(presentation.tone),
                    color: accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        presentation.assuranceTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: ApColorTokens.ink,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        presentation.assuranceMessage,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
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
    );
  }
}

final class _SafeReturnPathHero extends StatelessWidget {
  const _SafeReturnPathHero({
    required this.semanticLabel,
    required this.tone,
    required this.expanded,
  });

  final String semanticLabel;
  final _RecoveryTone tone;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final double height = largeText
        ? (expanded ? 194 : 174)
        : (expanded ? 284 : 226);
    final double scale = largeText ? 0.76 : (expanded ? 1 : 0.84);
    final Color accent = _accentFor(tone);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: SizedBox(
                width: 340,
                height: 250,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 250,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            accent.withValues(alpha: 0.14),
                            ApColorTokens.surface.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: -0.22,
                      child: Container(
                        width: 252,
                        height: 126,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(ApRadius.stage),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.24),
                          ),
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: 0.2,
                      child: Container(
                        width: 210,
                        height: 154,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(ApRadius.stage),
                          border: Border.all(
                            color: ApColorTokens.teal.withValues(alpha: 0.22),
                          ),
                        ),
                      ),
                    ),
                    ApMotionTransform(
                      offset: tone == _RecoveryTone.loading
                          ? const Offset(0, -0.035)
                          : Offset.zero,
                      turns: tone == _RecoveryTone.confirmation ? 0.01 : 0,
                      duration: ApMotionTokens.component,
                      child: _RecoveryDoor(tone: tone),
                    ),
                    Positioned(
                      right: 72,
                      bottom: 30,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ApColorTokens.surface,
                            width: 5,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: ApColorTokens.navy.withValues(alpha: 0.14),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          _iconFor(tone),
                          color: ApColorTokens.surface,
                          size: 24,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 34,
                      top: 76,
                      child: _RecoverySpark(color: ApColorTokens.purple),
                    ),
                    Positioned(
                      right: 28,
                      top: 54,
                      child: _RecoverySpark(color: ApColorTokens.orange),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _RecoveryDoor extends StatelessWidget {
  const _RecoveryDoor({required this.tone});

  final _RecoveryTone tone;

  @override
  Widget build(BuildContext context) {
    final bool stopped =
        tone == _RecoveryTone.blocking ||
        tone == _RecoveryTone.offline ||
        tone == _RecoveryTone.readOnly;
    final Color outer = stopped ? ApColorTokens.ink : ApColorTokens.navy;
    final Color inner = stopped
        ? ApColorTokens.softInk.withValues(alpha: 0.46)
        : ApColorTokens.blue.withValues(alpha: 0.36);
    return Container(
      width: 132,
      height: 174,
      padding: const EdgeInsets.fromLTRB(13, 14, 13, 12),
      decoration: BoxDecoration(
        color: outer,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(62),
          topRight: Radius.circular(62),
          bottomLeft: Radius.circular(ApRadius.button),
          bottomRight: Radius.circular(ApRadius.button),
        ),
        border: Border.all(
          color: ApColorTokens.blue.withValues(alpha: stopped ? 0.18 : 0.46),
          width: 5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              inner,
              stopped
                  ? ApColorTokens.ink.withValues(alpha: 0.7)
                  : ApColorTokens.navy,
            ],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(48),
            topRight: Radius.circular(48),
            bottomLeft: Radius.circular(10),
            bottomRight: Radius.circular(10),
          ),
          border: Border.all(color: ApColorTokens.teal.withValues(alpha: 0.46)),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (!stopped)
              Positioned(
                bottom: 8,
                child: ClipPath(
                  clipper: const _PathBeamClipper(),
                  child: Container(
                    width: 62,
                    height: 86,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          ApColorTokens.surface.withValues(alpha: 0.86),
                          ApColorTokens.blue.withValues(alpha: 0.12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Container(
              width: stopped ? 48 : 46,
              height: stopped ? 10 : 70,
              decoration: BoxDecoration(
                color: ApColorTokens.surface.withValues(
                  alpha: stopped ? 0.9 : 0.96,
                ),
                borderRadius: BorderRadius.circular(
                  stopped ? ApRadius.button : 22,
                ),
              ),
              child: stopped
                  ? null
                  : Align(
                      alignment: const Alignment(0.55, 0),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: ApColorTokens.teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PathBeamClipper extends CustomClipper<Path> {
  const _PathBeamClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width * 0.42, 0)
    ..lineTo(size.width * 0.58, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

final class _RecoverySpark extends StatelessWidget {
  const _RecoverySpark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: math.pi / 4,
    child: Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

enum _RecoveryTone {
  defaultState,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  readOnly,
  confirmation,
  reducedMotion,
  largeText,
}

final class _RecoveryPresentation {
  const _RecoveryPresentation({
    required this.tone,
    required this.overline,
    required this.title,
    required this.message,
    required this.assuranceLabel,
    required this.assuranceTitle,
    required this.assuranceMessage,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.footnote,
    required this.heroLabel,
    required this.loading,
    required this.announce,
  });

  final _RecoveryTone tone;
  final String overline;
  final String title;
  final String message;
  final String assuranceLabel;
  final String assuranceTitle;
  final String assuranceMessage;
  final String primaryLabel;
  final String secondaryLabel;
  final String footnote;
  final String heroLabel;
  final bool loading;
  final bool announce;
}

_RecoveryPresentation _presentationFor(
  AppLocalizations copy,
  ApScreenState<AccountRecoveryContent> state, {
  required bool reducedMotion,
  required bool largeText,
}) {
  if (state is ApScreenInitial<AccountRecoveryContent> && reducedMotion) {
    return _RecoveryPresentation(
      tone: _RecoveryTone.reducedMotion,
      overline: copy.accountRecoveryDefaultOverline,
      title: copy.accountRecoveryDefaultTitle,
      message: copy.accountRecoveryReducedMotionMessage,
      assuranceLabel: copy.accountRecoveryDefaultAssuranceLabel,
      assuranceTitle: copy.accountRecoveryReducedMotionAssuranceTitle,
      assuranceMessage: copy.accountRecoveryReducedMotionAssuranceMessage,
      primaryLabel: copy.accountRecoveryStartAction,
      secondaryLabel: copy.accountRecoveryBackToLoginAction,
      footnote: copy.accountRecoveryDefaultFootnote,
      heroLabel: copy.accountRecoveryReducedMotionHeroLabel,
      loading: false,
      announce: false,
    );
  }
  if (state is ApScreenInitial<AccountRecoveryContent> && largeText) {
    return _RecoveryPresentation(
      tone: _RecoveryTone.largeText,
      overline: copy.accountRecoveryDefaultOverline,
      title: copy.accountRecoveryDefaultTitle,
      message: copy.accountRecoveryLargeTextMessage,
      assuranceLabel: copy.accountRecoveryDefaultAssuranceLabel,
      assuranceTitle: copy.accountRecoveryDefaultAssuranceTitle,
      assuranceMessage: copy.accountRecoveryLargeTextAssuranceMessage,
      primaryLabel: copy.accountRecoveryStartAction,
      secondaryLabel: copy.accountRecoveryBackToLoginAction,
      footnote: copy.accountRecoveryLargeTextFootnote,
      heroLabel: copy.accountRecoveryDefaultHeroLabel,
      loading: false,
      announce: false,
    );
  }

  return switch (state) {
    ApScreenLoading<AccountRecoveryContent>() => _RecoveryPresentation(
      tone: _RecoveryTone.loading,
      overline: copy.accountRecoveryLoadingOverline,
      title: copy.accountRecoveryLoadingTitle,
      message: copy.accountRecoveryLoadingMessage,
      assuranceLabel: copy.accountRecoveryLoadingAssuranceLabel,
      assuranceTitle: copy.accountRecoveryLoadingAssuranceTitle,
      assuranceMessage: copy.accountRecoveryLoadingAssuranceMessage,
      primaryLabel: copy.accountRecoveryLoadingAction,
      secondaryLabel: copy.accountRecoveryBackToLoginAction,
      footnote: copy.accountRecoveryLoadingFootnote,
      heroLabel: copy.accountRecoveryLoadingHeroLabel,
      loading: true,
      announce: true,
    ),
    ApScreenContent<AccountRecoveryContent>(
      value: AccountRecoverySucceeded(),
    ) =>
      _RecoveryPresentation(
        tone: _RecoveryTone.success,
        overline: copy.accountRecoverySuccessOverline,
        title: copy.accountRecoverySuccessTitle,
        message: copy.accountRecoverySuccessMessage,
        assuranceLabel: copy.accountRecoverySuccessAssuranceLabel,
        assuranceTitle: copy.accountRecoverySuccessAssuranceTitle,
        assuranceMessage: copy.accountRecoverySuccessAssuranceMessage,
        primaryLabel: copy.accountRecoveryContinueAction,
        secondaryLabel: copy.accountRecoveryHelpAction,
        footnote: copy.accountRecoverySuccessFootnote,
        heroLabel: copy.accountRecoverySuccessHeroLabel,
        loading: false,
        announce: true,
      ),
    ApScreenContent<AccountRecoveryContent>(
      value: AccountRecoveryConfirmation(),
    ) =>
      _RecoveryPresentation(
        tone: _RecoveryTone.confirmation,
        overline: copy.accountRecoveryConfirmationOverline,
        title: copy.accountRecoveryConfirmationTitle,
        message: copy.accountRecoveryConfirmationMessage,
        assuranceLabel: copy.accountRecoveryConfirmationAssuranceLabel,
        assuranceTitle: copy.accountRecoveryConfirmationAssuranceTitle,
        assuranceMessage: copy.accountRecoveryConfirmationAssuranceMessage,
        primaryLabel: copy.accountRecoveryConfirmAction,
        secondaryLabel: copy.accountRecoveryBackAction,
        footnote: copy.accountRecoveryConfirmationFootnote,
        heroLabel: copy.accountRecoveryConfirmationHeroLabel,
        loading: false,
        announce: true,
      ),
    ApScreenRecoverableError<AccountRecoveryContent>() => _RecoveryPresentation(
      tone: _RecoveryTone.recoverable,
      overline: copy.accountRecoveryRecoverableOverline,
      title: copy.accountRecoveryRecoverableTitle,
      message: copy.accountRecoveryRecoverableMessage,
      assuranceLabel: copy.accountRecoveryRecoverableAssuranceLabel,
      assuranceTitle: copy.accountRecoveryRecoverableAssuranceTitle,
      assuranceMessage: copy.accountRecoveryRecoverableAssuranceMessage,
      primaryLabel: copy.accountRecoveryRetryAction,
      secondaryLabel: copy.accountRecoveryBackToLoginAction,
      footnote: copy.accountRecoveryRecoverableFootnote,
      heroLabel: copy.accountRecoveryRecoverableHeroLabel,
      loading: false,
      announce: true,
    ),
    ApScreenOfflineWithCache<AccountRecoveryContent>() ||
    ApScreenOfflineWithoutCache<AccountRecoveryContent>() =>
      _RecoveryPresentation(
        tone: _RecoveryTone.offline,
        overline: copy.accountRecoveryOfflineOverline,
        title: copy.accountRecoveryOfflineTitle,
        message: copy.accountRecoveryOfflineMessage,
        assuranceLabel: copy.accountRecoveryOfflineAssuranceLabel,
        assuranceTitle: copy.accountRecoveryOfflineAssuranceTitle,
        assuranceMessage: copy.accountRecoveryOfflineAssuranceMessage,
        primaryLabel: copy.accountRecoveryReconnectAction,
        secondaryLabel: copy.accountRecoveryBackToLoginAction,
        footnote: copy.accountRecoveryOfflineFootnote,
        heroLabel: copy.accountRecoveryOfflineHeroLabel,
        loading: false,
        announce: true,
      ),
    ApScreenReadOnly<AccountRecoveryContent>() => _RecoveryPresentation(
      tone: _RecoveryTone.readOnly,
      overline: copy.accountRecoveryReadOnlyOverline,
      title: copy.accountRecoveryReadOnlyTitle,
      message: copy.accountRecoveryReadOnlyMessage,
      assuranceLabel: copy.accountRecoveryReadOnlyAssuranceLabel,
      assuranceTitle: copy.accountRecoveryReadOnlyAssuranceTitle,
      assuranceMessage: copy.accountRecoveryReadOnlyAssuranceMessage,
      primaryLabel: copy.accountRecoveryBackToLoginAction,
      secondaryLabel: copy.accountRecoveryHelpAction,
      footnote: copy.accountRecoveryReadOnlyFootnote,
      heroLabel: copy.accountRecoveryReadOnlyHeroLabel,
      loading: false,
      announce: true,
    ),
    ApScreenBlockingError<AccountRecoveryContent>() ||
    ApScreenPermissionRequired<AccountRecoveryContent>() ||
    ApScreenPermissionDenied<AccountRecoveryContent>() ||
    ApScreenSessionExpired<AccountRecoveryContent>() ||
    ApScreenEmpty<AccountRecoveryContent>() => _RecoveryPresentation(
      tone: _RecoveryTone.blocking,
      overline: copy.accountRecoveryBlockingOverline,
      title: copy.accountRecoveryBlockingTitle,
      message: copy.accountRecoveryBlockingMessage,
      assuranceLabel: copy.accountRecoveryBlockingAssuranceLabel,
      assuranceTitle: copy.accountRecoveryBlockingAssuranceTitle,
      assuranceMessage: copy.accountRecoveryBlockingAssuranceMessage,
      primaryLabel: copy.accountRecoveryBackToLoginAction,
      secondaryLabel: copy.accountRecoveryHelpAction,
      footnote: copy.accountRecoveryBlockingFootnote,
      heroLabel: copy.accountRecoveryBlockingHeroLabel,
      loading: false,
      announce: true,
    ),
    ApScreenInitial<AccountRecoveryContent>() => _RecoveryPresentation(
      tone: _RecoveryTone.defaultState,
      overline: copy.accountRecoveryDefaultOverline,
      title: copy.accountRecoveryDefaultTitle,
      message: copy.accountRecoveryDefaultMessage,
      assuranceLabel: copy.accountRecoveryDefaultAssuranceLabel,
      assuranceTitle: copy.accountRecoveryDefaultAssuranceTitle,
      assuranceMessage: copy.accountRecoveryDefaultAssuranceMessage,
      primaryLabel: copy.accountRecoveryStartAction,
      secondaryLabel: copy.accountRecoveryBackToLoginAction,
      footnote: copy.accountRecoveryDefaultFootnote,
      heroLabel: copy.accountRecoveryDefaultHeroLabel,
      loading: false,
      announce: false,
    ),
  };
}

Color _accentFor(_RecoveryTone tone) => switch (tone) {
  _RecoveryTone.recoverable || _RecoveryTone.offline => ApColorTokens.orange,
  _RecoveryTone.blocking => ApColorTokens.coral,
  _RecoveryTone.confirmation => ApColorTokens.blue,
  _RecoveryTone.readOnly => ApColorTokens.softInk,
  _RecoveryTone.defaultState ||
  _RecoveryTone.loading ||
  _RecoveryTone.success ||
  _RecoveryTone.reducedMotion ||
  _RecoveryTone.largeText => ApColorTokens.teal,
};

IconData _iconFor(_RecoveryTone tone) => switch (tone) {
  _RecoveryTone.loading => Icons.more_horiz_rounded,
  _RecoveryTone.recoverable => Icons.refresh_rounded,
  _RecoveryTone.blocking => Icons.priority_high_rounded,
  _RecoveryTone.offline => Icons.wifi_off_rounded,
  _RecoveryTone.readOnly => Icons.info_outline_rounded,
  _RecoveryTone.confirmation => Icons.arrow_forward_rounded,
  _RecoveryTone.defaultState ||
  _RecoveryTone.success ||
  _RecoveryTone.reducedMotion ||
  _RecoveryTone.largeText => Icons.check_rounded,
};
