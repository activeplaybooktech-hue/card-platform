import 'dart:async';
import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/features/identity/email_otp_verification/application/email_otp_verification_controller.dart';
import 'package:family_mobile/features/identity/email_otp_verification/domain/email_otp_verification.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class _EmailCodeVisualTokens {
  static const double titleSize = 30;
  static const double largeTitleSize = 32;
  static const double primaryHeight = 54;
  static const double statusIconSize = 42;
  static const double surfaceRadius = 24;
  static const double compactHeroHeight = 190;
  static const double expandedHeroHeight = 248;
}

final class EmailOtpVerificationScreen extends ConsumerStatefulWidget {
  const EmailOtpVerificationScreen({
    required this.challenge,
    required this.email,
    required this.onBack,
    required this.onHelp,
    required this.onChangeEmail,
    required this.onVerified,
    super.key,
  });

  final AdultAuthChallengeAcknowledgement challenge;
  final String email;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onChangeEmail;
  final ValueChanged<AdultAuthSessionResult> onVerified;

  @override
  ConsumerState<EmailOtpVerificationScreen> createState() =>
      _EmailOtpVerificationScreenState();
}

final class _EmailOtpVerificationScreenState
    extends ConsumerState<EmailOtpVerificationScreen> {
  late final TextEditingController _codeController;
  Timer? _timer;
  DateTime _nowUtc = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _scheduleBegin();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _nowUtc = DateTime.now().toUtc());
      }
    });
  }

  @override
  void didUpdateWidget(covariant EmailOtpVerificationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.challenge.challengeId != widget.challenge.challengeId ||
        oldWidget.email != widget.email) {
      _codeController.clear();
      _scheduleBegin();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _scheduleBegin() {
    final String challengeId = widget.challenge.challengeId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.challenge.challengeId != challengeId) {
        return;
      }
      ref
          .read(emailOtpVerificationControllerProvider.notifier)
          .begin(challenge: widget.challenge, email: widget.email);
    });
  }

  @override
  Widget build(BuildContext context) {
    final EmailOtpVerificationModel model = ref.watch(
      emailOtpVerificationControllerProvider,
    );
    return EmailOtpVerificationView(
      model: model,
      codeController: _codeController,
      resendRemaining: model.remainingUntilResend(_nowUtc),
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onChangeEmail: widget.onChangeEmail,
      onCodeChanged: ref
          .read(emailOtpVerificationControllerProvider.notifier)
          .onCodeChanged,
      onPrimary: () => _handlePrimary(model),
      onResend: () => _handleResend(model),
      onCancel: () {
        ref.read(emailOtpVerificationControllerProvider.notifier).cancel();
      },
    );
  }

  Future<void> _handlePrimary(EmailOtpVerificationModel model) async {
    switch (model.screenState) {
      case ApScreenContent<EmailOtpVerificationContent>(
        value: EmailOtpVerificationSucceeded(session: final session),
      ):
        widget.onVerified(session);
        return;
      case ApScreenBlockingError<EmailOtpVerificationContent>():
        widget.onBack();
        return;
      case ApScreenLoading<EmailOtpVerificationContent>():
        return;
      case ApScreenInitial<EmailOtpVerificationContent>() ||
          ApScreenOfflineWithCache<EmailOtpVerificationContent>() ||
          ApScreenOfflineWithoutCache<EmailOtpVerificationContent>() ||
          ApScreenRecoverableError<EmailOtpVerificationContent>() ||
          ApScreenEmpty<EmailOtpVerificationContent>() ||
          ApScreenPermissionRequired<EmailOtpVerificationContent>() ||
          ApScreenPermissionDenied<EmailOtpVerificationContent>() ||
          ApScreenSessionExpired<EmailOtpVerificationContent>() ||
          ApScreenReadOnly<EmailOtpVerificationContent>():
        await ref
            .read(emailOtpVerificationControllerProvider.notifier)
            .verify(_codeController.text);
        return;
    }
  }

  Future<void> _handleResend(EmailOtpVerificationModel model) async {
    if (model.remainingUntilResend(_nowUtc) > Duration.zero) {
      return;
    }
    final bool accepted = await ref
        .read(emailOtpVerificationControllerProvider.notifier)
        .resend(nowUtc: _nowUtc);
    if (mounted && accepted) {
      _codeController.clear();
      setState(() => _nowUtc = DateTime.now().toUtc());
    }
  }
}

final class EmailOtpVerificationView extends StatelessWidget {
  const EmailOtpVerificationView({
    required this.model,
    required this.codeController,
    required this.resendRemaining,
    required this.onBack,
    required this.onHelp,
    required this.onChangeEmail,
    required this.onCodeChanged,
    required this.onPrimary,
    required this.onResend,
    required this.onCancel,
    super.key,
  });

  final EmailOtpVerificationModel model;
  final TextEditingController codeController;
  final Duration resendRemaining;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onChangeEmail;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onPrimary;
  final VoidCallback onResend;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final _EmailCodePresentation presentation = _presentationFor(
      copy,
      model.screenState,
      reducedMotion: reducedMotion,
      largeText: largeText,
    );
    return ApTrustIdentityShell(
      child: ApStateView<EmailOtpVerificationContent>.custom(
        state: model.screenState,
        customBuilder:
            (
              BuildContext context,
              ApScreenState<EmailOtpVerificationContent> state,
            ) => LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Size window = MediaQuery.sizeOf(context);
                final bool sideBySide =
                    constraints.maxWidth >= ApBreakpoints.medium &&
                    window.height <= 900;
                final Widget hero = _EmailSignalHero(
                  semanticLabel: copy.emailCodeHeroLabel,
                  tone: presentation.tone,
                  expanded: constraints.maxWidth >= ApBreakpoints.compact,
                );
                final Widget details = _EmailCodeDetails(
                  model: model,
                  presentation: presentation,
                  codeController: codeController,
                  resendRemaining: resendRemaining,
                  onHelp: onHelp,
                  onChangeEmail: onChangeEmail,
                  onCodeChanged: onCodeChanged,
                  onPrimary: onPrimary,
                  onResend: onResend,
                  onCancel: onCancel,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    ApTrustVerificationHeader(
                      backSemanticLabel: copy.emailCodeBackAction,
                      logoSemanticLabel: copy.logoSemanticLabel,
                      helpLabel: copy.emailCodeHelpAction,
                      onBack: onBack,
                      onHelp: onHelp,
                    ),
                    SizedBox(height: sideBySide ? ApSpacing.groupSmall : 8),
                    if (sideBySide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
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

final class _EmailCodeDetails extends StatelessWidget {
  const _EmailCodeDetails({
    required this.model,
    required this.presentation,
    required this.codeController,
    required this.resendRemaining,
    required this.onHelp,
    required this.onChangeEmail,
    required this.onCodeChanged,
    required this.onPrimary,
    required this.onResend,
    required this.onCancel,
  });

  final EmailOtpVerificationModel model;
  final _EmailCodePresentation presentation;
  final TextEditingController codeController;
  final Duration resendRemaining;
  final VoidCallback onHelp;
  final VoidCallback onChangeEmail;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onPrimary;
  final VoidCallback onResend;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ApStateTransition(
          duration: ApMotionTokens.micro,
          child: _EmailCodeCopy(
            key: ValueKey<_EmailCodeTone>(presentation.tone),
            overline: presentation.overline,
            title: presentation.title,
            message: presentation.message,
          ),
        ),
        const SizedBox(height: 12),
        _EmailRecipient(
          maskedEmail: maskAdultEmail(model.email),
          changeLabel: copy.emailCodeChangeEmailAction,
          loading: presentation.tone == _EmailCodeTone.loading,
          onChangeEmail: onChangeEmail,
        ),
        const SizedBox(height: 18),
        ApStateTransition(
          duration: ApMotionTokens.micro,
          child: presentation.showForm
              ? _EmailCodeForm(
                  key: ValueKey<_EmailCodeTone>(presentation.tone),
                  model: model,
                  presentation: presentation,
                  codeController: codeController,
                  onCodeChanged: onCodeChanged,
                  onPrimary: onPrimary,
                )
              : _EmailCodeStatus(
                  key: ValueKey<_EmailCodeTone>(presentation.tone),
                  presentation: presentation,
                  onPrimary: onPrimary,
                ),
        ),
        _EmailCodeFooter(
          presentation: presentation,
          resendRemaining: resendRemaining,
          onResend: onResend,
          onCancel: onCancel,
          onHelp: onHelp,
          onChangeEmail: onChangeEmail,
        ),
      ],
    );
  }
}

final class _EmailCodeCopy extends StatelessWidget {
  const _EmailCodeCopy({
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
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: MediaQuery.textScalerOf(context).scale(1) >= 1.7
                  ? _EmailCodeVisualTokens.largeTitleSize
                  : _EmailCodeVisualTokens.titleSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    ),
  );
}

final class _EmailRecipient extends StatelessWidget {
  const _EmailRecipient({
    required this.maskedEmail,
    required this.changeLabel,
    required this.loading,
    required this.onChangeEmail,
  });

  final String maskedEmail;
  final String changeLabel;
  final bool loading;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.center,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        borderRadius: BorderRadius.circular(ApRadius.button * 2),
        border: Border.all(color: ApColorTokens.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.05),
            blurRadius: ApSpacing.cardSmall,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 3, 5, 3),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          children: <Widget>[
            Text(
              maskedEmail,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: ApColorTokens.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            ApTertiaryButton(
              label: changeLabel,
              onPressed: loading ? null : onChangeEmail,
            ),
          ],
        ),
      ),
    ),
  );
}

final class _EmailCodeForm extends StatelessWidget {
  const _EmailCodeForm({
    required this.model,
    required this.presentation,
    required this.codeController,
    required this.onCodeChanged,
    required this.onPrimary,
    super.key,
  });

  final EmailOtpVerificationModel model;
  final _EmailCodePresentation presentation;
  final TextEditingController codeController;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String? error = switch (model.fieldIssue) {
      EmailOtpFieldIssue.required => copy.emailCodeRequiredError,
      EmailOtpFieldIssue.digitsOnly => copy.emailCodeDigitsError,
      null => null,
    };
    return DecoratedBox(
      decoration: _surfaceDecoration(presentation.tone),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardLarge),
        child: AutofillGroup(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: codeController,
            builder:
                (BuildContext context, TextEditingValue value, Widget? child) =>
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        ApOtpField(
                          label: copy.emailCodeFieldLabel,
                          hintText: copy.emailCodeFieldHint,
                          helperText: presentation.fieldHelper,
                          showLabelAbove: true,
                          errorText: error,
                          controller: codeController,
                          enabled: presentation.tone != _EmailCodeTone.loading,
                          onChanged: onCodeChanged,
                          onSubmitted: value.text.trim().isEmpty
                              ? null
                              : (_) => onPrimary(),
                          prefixIcon: Icon(
                            Icons.more_horiz_rounded,
                            color: ApColorTokens.teal,
                          ),
                        ),
                        const SizedBox(height: ApSpacing.ctaGap),
                        ApPrimaryButton(
                          label: presentation.primaryLabel,
                          minimumHeight: _EmailCodeVisualTokens.primaryHeight,
                          onPressed: value.text.trim().isEmpty
                              ? null
                              : onPrimary,
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}

final class _EmailCodeStatus extends StatelessWidget {
  const _EmailCodeStatus({
    required this.presentation,
    required this.onPrimary,
    super.key,
  });

  final _EmailCodePresentation presentation;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: _surfaceDecoration(presentation.tone),
    child: Padding(
      padding: const EdgeInsets.all(ApSpacing.cardLarge),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: _EmailCodeVisualTokens.statusIconSize,
                    height: _EmailCodeVisualTokens.statusIconSize,
                    decoration: BoxDecoration(
                      color: _toneColor(
                        presentation.tone,
                      ).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(ApRadius.button),
                    ),
                    child: presentation.tone == _EmailCodeTone.loading
                        ? Padding(
                            padding: const EdgeInsets.all(11),
                            child: CircularProgressIndicator(
                              strokeWidth: ApComponentTokens.progressStroke,
                              color: ApColorTokens.teal,
                            ),
                          )
                        : Icon(
                            _toneIcon(presentation.tone),
                            color: _toneForeground(presentation.tone),
                          ),
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        presentation.statusTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: ApColorTokens.navy,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        presentation.statusNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            ApPrimaryButton(
              label: presentation.primaryLabel,
              loading: presentation.tone == _EmailCodeTone.loading,
              loadingSemanticLabel: presentation.primaryLabel,
              minimumHeight: _EmailCodeVisualTokens.primaryHeight,
              onPressed: presentation.tone == _EmailCodeTone.loading
                  ? null
                  : onPrimary,
            ),
          ],
        ),
      ),
    ),
  );
}

final class _EmailCodeFooter extends StatelessWidget {
  const _EmailCodeFooter({
    required this.presentation,
    required this.resendRemaining,
    required this.onResend,
    required this.onCancel,
    required this.onHelp,
    required this.onChangeEmail,
  });

  final _EmailCodePresentation presentation;
  final Duration resendRemaining;
  final VoidCallback onResend;
  final VoidCallback onCancel;
  final VoidCallback onHelp;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    if (presentation.tone == _EmailCodeTone.success) {
      return const SizedBox(height: 12);
    }

    final String prompt;
    final String action;
    final VoidCallback callback;
    final bool enabled;
    switch (presentation.tone) {
      case _EmailCodeTone.loading:
        prompt = copy.emailCodeLoadingStatus;
        action = copy.emailCodeCancelAction;
        callback = onCancel;
        enabled = true;
        break;
      case _EmailCodeTone.warning:
        prompt = copy.emailCodeNeedNewPrompt;
        action = resendRemaining > Duration.zero
            ? copy.emailCodeResendWait(_formatRemaining(resendRemaining))
            : copy.emailCodeResendAction;
        callback = onResend;
        enabled = resendRemaining <= Duration.zero;
        break;
      case _EmailCodeTone.blocking:
        prompt = copy.emailCodeNeedHelpPrompt;
        action = copy.emailCodeNeedHelpAction;
        callback = onHelp;
        enabled = true;
        break;
      case _EmailCodeTone.offline:
        prompt = copy.emailCodeUnsentPrompt;
        action = copy.emailCodeChangeEmailAction;
        callback = onChangeEmail;
        enabled = true;
        break;
      case _EmailCodeTone.standard:
        prompt = copy.emailCodeResendPrompt;
        action = resendRemaining > Duration.zero
            ? copy.emailCodeResendWait(_formatRemaining(resendRemaining))
            : copy.emailCodeResendAction;
        callback = onResend;
        enabled = resendRemaining <= Duration.zero;
        break;
      case _EmailCodeTone.success:
        return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        container: true,
        liveRegion: resendRemaining > Duration.zero,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              prompt,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
            ApTertiaryButton(
              label: action,
              onPressed: enabled ? callback : null,
            ),
          ],
        ),
      ),
    );
  }
}

final class _EmailSignalHero extends StatelessWidget {
  const _EmailSignalHero({
    required this.semanticLabel,
    required this.tone,
    required this.expanded,
  });

  final String semanticLabel;
  final _EmailCodeTone tone;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final double height = largeText
        ? (expanded ? 190 : 150)
        : (expanded
              ? _EmailCodeVisualTokens.expandedHeroHeight
              : _EmailCodeVisualTokens.compactHeroHeight);
    final double scale = largeText ? 0.76 : (expanded ? 1 : 0.86);
    final Color accent = _toneColor(tone);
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
                width: 330,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 222,
                      height: 178,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            accent.withValues(alpha: 0.12),
                            accent.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    _EmailOrbit(
                      width: 245,
                      height: 105,
                      turns: -0.08,
                      color: accent.withValues(alpha: 0.35),
                    ),
                    _EmailOrbit(
                      width: 178,
                      height: 178,
                      turns: 0.08,
                      dashed: true,
                      color: accent.withValues(alpha: 0.26),
                    ),
                    Positioned(
                      left: 48,
                      top: 57,
                      child: _EmailSpark(color: ApColorTokens.purple),
                    ),
                    Positioned(
                      right: 43,
                      top: 70,
                      child: _EmailSpark(color: ApColorTokens.orange),
                    ),
                    ApMotionTransform(
                      offset: tone == _EmailCodeTone.offline
                          ? const Offset(0, 0.03)
                          : Offset.zero,
                      turns: 0,
                      duration: ApMotionTokens.component,
                      child: _Envelope(tone: tone),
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

final class _Envelope extends StatelessWidget {
  const _Envelope({required this.tone});

  final _EmailCodeTone tone;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 174,
    height: 154,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: <Widget>[
        Positioned(
          top: 0,
          child: Container(
            width: 96,
            height: 90,
            padding: const EdgeInsets.only(top: 28),
            decoration: BoxDecoration(
              color: ApColorTokens.surface,
              borderRadius: BorderRadius.circular(ApRadius.button),
              border: Border.all(color: ApColorTokens.border),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: ApColorTokens.navy.withValues(alpha: 0.09),
                  blurRadius: ApSpacing.cardSmall,
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: ApColorTokens.teal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: 158,
          height: 108,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFF0B4688), Color(0xFF018BFD)],
            ),
            borderRadius: BorderRadius.circular(ApRadius.card),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: ApColorTokens.navy.withValues(alpha: 0.22),
                blurRadius: ApSpacing.groupSmall,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ApRadius.card),
            child: CustomPaint(painter: const _EnvelopeFoldPainter()),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 20,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _toneColor(tone),
              shape: BoxShape.circle,
              border: Border.all(color: ApColorTokens.surface, width: 5),
            ),
            child: tone == _EmailCodeTone.loading
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      strokeWidth: ApComponentTokens.progressStroke,
                      color: ApColorTokens.surface,
                    ),
                  )
                : Icon(
                    _toneIcon(tone),
                    color: tone == _EmailCodeTone.warning
                        ? ApColorTokens.navy
                        : ApColorTokens.surface,
                    size: 22,
                  ),
          ),
        ),
      ],
    ),
  );
}

final class _EnvelopeFoldPainter extends CustomPainter {
  const _EnvelopeFoldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dark = Paint()..color = const Color(0xFF073470);
    final Paint mid = Paint()..color = const Color(0xFF0B5298);
    canvas
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width / 2, size.height * 0.62)
          ..lineTo(0, size.height)
          ..close(),
        mid,
      )
      ..drawPath(
        Path()
          ..moveTo(size.width, 0)
          ..lineTo(size.width / 2, size.height * 0.62)
          ..lineTo(size.width, size.height)
          ..close(),
        dark,
      )
      ..drawPath(
        Path()
          ..moveTo(0, size.height)
          ..lineTo(size.width / 2, size.height * 0.48)
          ..lineTo(size.width, size.height)
          ..close(),
        Paint()..color = const Color(0xFF0A5CAA),
      );
  }

  @override
  bool shouldRepaint(covariant _EnvelopeFoldPainter oldDelegate) => false;
}

final class _EmailOrbit extends StatelessWidget {
  const _EmailOrbit({
    required this.width,
    required this.height,
    required this.turns,
    required this.color,
    this.dashed = false,
  });

  final double width;
  final double height;
  final double turns;
  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: turns * math.pi * 2,
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height),
        border: Border.all(
          color: color,
          width: dashed ? 1 : 1.4,
          style: dashed ? BorderStyle.none : BorderStyle.solid,
        ),
      ),
      child: dashed
          ? CustomPaint(painter: _DashedEllipsePainter(color: color))
          : null,
    ),
  );
}

final class _DashedEllipsePainter extends CustomPainter {
  const _DashedEllipsePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var degrees = 0; degrees < 360; degrees += 16) {
      canvas.drawArc(
        rect,
        degrees * math.pi / 180,
        8 * math.pi / 180,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedEllipsePainter oldDelegate) =>
      oldDelegate.color != color;
}

final class _EmailSpark extends StatelessWidget {
  const _EmailSpark({required this.color});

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

enum _EmailCodeTone { standard, loading, success, warning, blocking, offline }

final class _EmailCodePresentation {
  const _EmailCodePresentation({
    required this.tone,
    required this.overline,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.showForm,
    this.fieldHelper = '',
    this.statusTitle = '',
    this.statusNote = '',
  });

  final _EmailCodeTone tone;
  final String overline;
  final String title;
  final String message;
  final String primaryLabel;
  final bool showForm;
  final String fieldHelper;
  final String statusTitle;
  final String statusNote;
}

_EmailCodePresentation _presentationFor(
  AppLocalizations copy,
  ApScreenState<EmailOtpVerificationContent> state, {
  required bool reducedMotion,
  required bool largeText,
}) => switch (state) {
  ApScreenInitial<EmailOtpVerificationContent>() => _EmailCodePresentation(
    tone: _EmailCodeTone.standard,
    overline: copy.emailCodeDefaultOverline,
    title: copy.emailCodeDefaultTitle,
    message: largeText
        ? copy.emailCodeLargeTextMessage
        : copy.emailCodeDefaultMessage,
    primaryLabel: copy.emailCodeVerifyAction,
    showForm: true,
    fieldHelper: reducedMotion
        ? copy.emailCodeReducedMotionHelper
        : copy.emailCodeFieldHelper,
  ),
  ApScreenLoading<EmailOtpVerificationContent>() => _EmailCodePresentation(
    tone: _EmailCodeTone.loading,
    overline: copy.emailCodeLoadingOverline,
    title: copy.emailCodeLoadingTitle,
    message: copy.emailCodeLoadingMessage,
    primaryLabel: copy.emailCodeLoadingAction,
    showForm: false,
    statusTitle: copy.emailCodeLoadingStatus,
    statusNote: copy.emailCodeLoadingNote,
  ),
  ApScreenContent<EmailOtpVerificationContent>(
    value: EmailOtpVerificationSucceeded(),
  ) =>
    _EmailCodePresentation(
      tone: _EmailCodeTone.success,
      overline: copy.emailCodeSuccessOverline,
      title: copy.emailCodeSuccessTitle,
      message: copy.emailCodeSuccessMessage,
      primaryLabel: copy.emailCodeContinueAction,
      showForm: false,
      statusTitle: copy.emailCodeSuccessStatus,
      statusNote: copy.emailCodeSuccessNote,
    ),
  ApScreenRecoverableError<EmailOtpVerificationContent>() =>
    _EmailCodePresentation(
      tone: _EmailCodeTone.warning,
      overline: copy.emailCodeRecoverableOverline,
      title: copy.emailCodeRecoverableTitle,
      message: copy.emailCodeRecoverableMessage,
      primaryLabel: copy.emailCodeVerifyAgainAction,
      showForm: true,
      fieldHelper: copy.emailCodeRecoverableNote,
    ),
  ApScreenBlockingError<EmailOtpVerificationContent>() =>
    _EmailCodePresentation(
      tone: _EmailCodeTone.blocking,
      overline: copy.emailCodeBlockingOverline,
      title: copy.emailCodeBlockingTitle,
      message: copy.emailCodeBlockingMessage,
      primaryLabel: copy.emailCodeBackActionLabel,
      showForm: false,
      statusTitle: copy.emailCodeBlockingStatus,
      statusNote: copy.emailCodeBlockingNote,
    ),
  ApScreenOfflineWithCache<EmailOtpVerificationContent>() ||
  ApScreenOfflineWithoutCache<EmailOtpVerificationContent>() =>
    _EmailCodePresentation(
      tone: _EmailCodeTone.offline,
      overline: copy.emailCodeOfflineOverline,
      title: copy.emailCodeOfflineTitle,
      message: copy.emailCodeOfflineMessage,
      primaryLabel: copy.emailCodeReconnectAction,
      showForm: false,
      statusTitle: copy.emailCodeOfflineStatus,
      statusNote: copy.emailCodeOfflineNote,
    ),
  ApScreenEmpty<EmailOtpVerificationContent>() ||
  ApScreenPermissionRequired<EmailOtpVerificationContent>() ||
  ApScreenPermissionDenied<EmailOtpVerificationContent>() ||
  ApScreenSessionExpired<EmailOtpVerificationContent>() ||
  ApScreenReadOnly<EmailOtpVerificationContent>() => _EmailCodePresentation(
    tone: _EmailCodeTone.blocking,
    overline: copy.emailCodeBlockingOverline,
    title: copy.emailCodeBlockingTitle,
    message: copy.emailCodeBlockingMessage,
    primaryLabel: copy.emailCodeBackActionLabel,
    showForm: false,
    statusTitle: copy.emailCodeBlockingStatus,
    statusNote: copy.emailCodeBlockingNote,
  ),
};

BoxDecoration _surfaceDecoration(_EmailCodeTone tone) => BoxDecoration(
  color: switch (tone) {
    _EmailCodeTone.success => const Color(0xFFF8FFFE),
    _EmailCodeTone.warning || _EmailCodeTone.offline => const Color(0xFFFFFBF2),
    _EmailCodeTone.blocking => const Color(0xFFFFF8F7),
    _ => ApColorTokens.surface,
  },
  borderRadius: BorderRadius.circular(_EmailCodeVisualTokens.surfaceRadius),
  border: Border.all(
    color: switch (tone) {
      _EmailCodeTone.success => ApColorTokens.teal.withValues(alpha: 0.3),
      _EmailCodeTone.warning ||
      _EmailCodeTone.offline => ApColorTokens.orange.withValues(alpha: 0.42),
      _EmailCodeTone.blocking => ApColorTokens.coral.withValues(alpha: 0.3),
      _ => ApColorTokens.border,
    },
  ),
  boxShadow: <BoxShadow>[
    BoxShadow(
      color: ApColorTokens.navy.withValues(alpha: 0.08),
      blurRadius: ApSpacing.groupLarge,
      offset: const Offset(0, ApSpacing.cardSmall),
    ),
  ],
);

Color _toneColor(_EmailCodeTone tone) => switch (tone) {
  _EmailCodeTone.warning || _EmailCodeTone.offline => ApColorTokens.orange,
  _EmailCodeTone.blocking => ApColorTokens.coral,
  _ => ApColorTokens.teal,
};

Color _toneForeground(_EmailCodeTone tone) => switch (tone) {
  _EmailCodeTone.warning || _EmailCodeTone.offline => Color.lerp(
    ApColorTokens.navy,
    ApColorTokens.orange,
    0.35,
  )!,
  _EmailCodeTone.blocking => Color.lerp(
    ApColorTokens.navy,
    ApColorTokens.coral,
    0.58,
  )!,
  _ => Color.lerp(ApColorTokens.navy, ApColorTokens.teal, 0.7)!,
};

IconData _toneIcon(_EmailCodeTone tone) => switch (tone) {
  _EmailCodeTone.success => Icons.check_rounded,
  _EmailCodeTone.warning => Icons.refresh_rounded,
  _EmailCodeTone.blocking => Icons.priority_high_rounded,
  _EmailCodeTone.offline => Icons.wifi_off_rounded,
  _ => Icons.alternate_email_rounded,
};

String _formatRemaining(Duration duration) {
  final int seconds = math.max(0, duration.inSeconds);
  final int minutes = seconds ~/ 60;
  final int remainder = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${remainder.toString().padLeft(2, '0')}';
}

String maskAdultEmail(String email) {
  final int separator = email.lastIndexOf('@');
  if (separator <= 0 || separator == email.length - 1) {
    return '***';
  }
  final String local = email.substring(0, separator);
  final String domain = email.substring(separator + 1);
  final int visibleCount = math.min(local.length, local.length > 1 ? 2 : 1);
  return '${local.substring(0, visibleCount)}***@$domain';
}
