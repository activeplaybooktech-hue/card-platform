import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/adult_entry/application/adult_auth_entry_controller.dart';
import 'package:family_mobile/features/identity/adult_entry/domain/adult_auth_challenge.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AdultAuthEntryScreen extends ConsumerStatefulWidget {
  const AdultAuthEntryScreen({
    required this.onBack,
    required this.onHelp,
    this.onChallengeReady,
    this.onRecoveryRequested,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onHelp;
  final ValueChanged<AdultAuthChallengeAcknowledgement>? onChallengeReady;
  final ValueChanged<String>? onRecoveryRequested;

  @override
  ConsumerState<AdultAuthEntryScreen> createState() =>
      _AdultAuthEntryScreenState();
}

final class _AdultAuthEntryScreenState
    extends ConsumerState<AdultAuthEntryScreen> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: ref.read(adultAuthEntryControllerProvider).lastEmail,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AdultAuthEntryModel model = ref.watch(
      adultAuthEntryControllerProvider,
    );
    return AdultAuthEntryView(
      model: model,
      emailController: _emailController,
      onBack: widget.onBack,
      onHelp: () {
        final ValueChanged<String>? onRecoveryRequested =
            widget.onRecoveryRequested;
        if (onRecoveryRequested != null) {
          onRecoveryRequested(_emailController.text);
        } else {
          widget.onHelp();
        }
      },
      onPurposeChanged: ref
          .read(adultAuthEntryControllerProvider.notifier)
          .selectPurpose,
      onSubmit: (AdultAuthMethod method) async {
        final AdultAuthChallengeAcknowledgement? acknowledgement = await ref
            .read(adultAuthEntryControllerProvider.notifier)
            .submit(email: _emailController.text, method: method);
        if (mounted && acknowledgement != null) {
          widget.onChallengeReady?.call(acknowledgement);
        }
      },
      onRetry: () async {
        final AdultAuthChallengeAcknowledgement? acknowledgement = await ref
            .read(adultAuthEntryControllerProvider.notifier)
            .retry();
        if (mounted && acknowledgement != null) {
          widget.onChallengeReady?.call(acknowledgement);
        }
      },
      onReset: ref.read(adultAuthEntryControllerProvider.notifier).reset,
    );
  }
}

final class AdultAuthEntryView extends StatelessWidget {
  const AdultAuthEntryView({
    required this.model,
    required this.emailController,
    required this.onBack,
    required this.onHelp,
    required this.onPurposeChanged,
    required this.onSubmit,
    required this.onRetry,
    required this.onReset,
    super.key,
  });

  final AdultAuthEntryModel model;
  final TextEditingController emailController;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final ValueChanged<AdultAuthPurpose> onPurposeChanged;
  final ValueChanged<AdultAuthMethod> onSubmit;
  final VoidCallback onRetry;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _AdultAuthPresentation presentation = _presentationFor(copy, model);
    return ApTrustIdentityShell(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size window = MediaQuery.sizeOf(context);
          final bool useSideBySide =
              constraints.maxWidth >= 760 && window.height <= 900;
          final Widget hero = _AdultIdentityHero(
            semanticLabel: copy.adultAuthHeroLabel,
            visualState: presentation.visualState,
            expanded: constraints.maxWidth >= ApBreakpoints.compact,
          );
          final Widget details = _AdultAuthDetails(
            model: model,
            presentation: presentation,
            emailController: emailController,
            onHelp: onHelp,
            onPurposeChanged: onPurposeChanged,
            onSubmit: onSubmit,
            onRetry: onRetry,
            onReset: onReset,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ApTrustIdentityHeader(
                backSemanticLabel: copy.adultAuthBackAction,
                logoSemanticLabel: copy.logoSemanticLabel,
                onBack: onBack,
              ),
              SizedBox(height: useSideBySide ? 24 : 12),
              if (useSideBySide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: hero),
                    const SizedBox(width: ApSpacing.groupLarge),
                    Expanded(child: details),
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

final class _AdultAuthDetails extends StatelessWidget {
  const _AdultAuthDetails({
    required this.model,
    required this.presentation,
    required this.emailController,
    required this.onHelp,
    required this.onPurposeChanged,
    required this.onSubmit,
    required this.onRetry,
    required this.onReset,
  });

  final AdultAuthEntryModel model;
  final _AdultAuthPresentation presentation;
  final TextEditingController emailController;
  final VoidCallback onHelp;
  final ValueChanged<AdultAuthPurpose> onPurposeChanged;
  final ValueChanged<AdultAuthMethod> onSubmit;
  final VoidCallback onRetry;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ApStateTransition(
          duration: ApMotionTokens.micro,
          child: ApTrustIdentityCopy(
            key: ValueKey<_AdultAuthVisualState>(presentation.visualState),
            overline: copy.adultAuthOverline,
            title: presentation.title,
            message: presentation.message,
          ),
        ),
        const SizedBox(height: 18),
        ApStateTransition(
          duration: ApMotionTokens.micro,
          child: presentation.showForm
              ? _AdultAuthForm(
                  key: ValueKey<String>(
                    'adult-auth-form-${model.purpose.name}',
                  ),
                  model: model,
                  presentation: presentation,
                  emailController: emailController,
                  onPurposeChanged: onPurposeChanged,
                  onSubmit: onSubmit,
                )
              : _AdultAuthResult(
                  key: ValueKey<_AdultAuthVisualState>(
                    presentation.visualState,
                  ),
                  presentation: presentation,
                  onPrimary:
                      presentation.visualState ==
                              _AdultAuthVisualState.recoverable ||
                          presentation.visualState ==
                              _AdultAuthVisualState.offline
                      ? onRetry
                      : onReset,
                ),
        ),
        const SizedBox(height: 8),
        ApTertiaryButton(
          label: copy.adultAuthHelpAction,
          onPressed: presentation.loading ? null : onHelp,
        ),
        Text(
          copy.adultAuthSafeFootnote,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _AdultAuthForm extends StatelessWidget {
  const _AdultAuthForm({
    required this.model,
    required this.presentation,
    required this.emailController,
    required this.onPurposeChanged,
    required this.onSubmit,
    super.key,
  });

  final AdultAuthEntryModel model;
  final _AdultAuthPresentation presentation;
  final TextEditingController emailController;
  final ValueChanged<AdultAuthPurpose> onPurposeChanged;
  final ValueChanged<AdultAuthMethod> onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String? emailError = switch (model.emailIssue) {
      AdultEmailIssue.required => copy.adultAuthEmailRequiredError,
      AdultEmailIssue.invalid => copy.adultAuthEmailInvalidError,
      null => null,
    };
    final AdultAuthPurpose nextPurpose = model.purpose == AdultAuthPurpose.login
        ? AdultAuthPurpose.register
        : AdultAuthPurpose.login;
    return AutofillGroup(
      child: ApTrustIdentityFormSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ApTextField(
              label: copy.adultAuthEmailLabel,
              hintText: copy.adultAuthEmailHint,
              helperText: copy.adultAuthEmailHelper,
              errorText: emailError,
              controller: emailController,
              enabled: !presentation.loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.email],
              prefixIcon: Icon(
                Icons.alternate_email_rounded,
                color: ApColorTokens.teal,
              ),
              onSubmitted: presentation.loading
                  ? null
                  : (String value) => onSubmit(AdultAuthMethod.passkey),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ApTertiaryButton(
                label: model.purpose == AdultAuthPurpose.login
                    ? copy.adultAuthSwitchToRegister
                    : copy.adultAuthSwitchToLogin,
                onPressed: presentation.loading
                    ? null
                    : () => onPurposeChanged(nextPurpose),
              ),
            ),
            const SizedBox(height: 10),
            ApPrimaryButton(
              label:
                  presentation.loading &&
                      model.lastMethod == AdultAuthMethod.passkey
                  ? copy.adultAuthLoadingAction
                  : copy.adultAuthPasskeyAction,
              loading:
                  presentation.loading &&
                  model.lastMethod == AdultAuthMethod.passkey,
              loadingSemanticLabel: copy.adultAuthLoadingAction,
              onPressed: presentation.loading
                  ? null
                  : () => onSubmit(AdultAuthMethod.passkey),
            ),
            const SizedBox(height: 8),
            Text(
              copy.adultAuthPasskeyExplanation,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
            const SizedBox(height: ApSpacing.ctaGap),
            ApSecondaryButton(
              label:
                  presentation.loading &&
                      model.lastMethod == AdultAuthMethod.emailOtp
                  ? copy.adultAuthLoadingAction
                  : copy.adultAuthEmailOtpAction,
              loading:
                  presentation.loading &&
                  model.lastMethod == AdultAuthMethod.emailOtp,
              loadingSemanticLabel: copy.adultAuthLoadingAction,
              onPressed: presentation.loading
                  ? null
                  : () => onSubmit(AdultAuthMethod.emailOtp),
            ),
            if (presentation.inlineNote case final String note) ...<Widget>[
              const SizedBox(height: ApSpacing.ctaGap),
              ApInlineMessage(
                message: note,
                semanticLabel: note,
                tone: ApMessageTone.warning,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _AdultAuthResult extends StatelessWidget {
  const _AdultAuthResult({
    required this.presentation,
    required this.onPrimary,
    super.key,
  });

  final _AdultAuthPresentation presentation;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) => ApTrustIdentityFormSurface(
    child: Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: ApComponentTokens.stateIconSize,
              height: ApComponentTokens.stateIconSize,
              decoration: BoxDecoration(
                color: presentation.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(presentation.icon, color: presentation.accent),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            presentation.resultNote,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ApPrimaryButton(
            label: presentation.primaryLabel,
            onPressed: onPrimary,
          ),
        ],
      ),
    ),
  );
}

final class _AdultIdentityHero extends StatelessWidget {
  const _AdultIdentityHero({
    required this.semanticLabel,
    required this.visualState,
    required this.expanded,
  });

  final String semanticLabel;
  final _AdultAuthVisualState visualState;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final double height = largeText
        ? (expanded ? 184 : 148)
        : (expanded ? 248 : 194);
    final double scale = expanded ? 1 : 0.82;
    final Color accent = switch (visualState) {
      _AdultAuthVisualState.recoverable ||
      _AdultAuthVisualState.offline => ApColorTokens.orange,
      _AdultAuthVisualState.blocking => ApColorTokens.coral,
      _ => ApColorTokens.teal,
    };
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
                      width: 260,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.08),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    ApMotionTransform(
                      offset: visualState == _AdultAuthVisualState.loading
                          ? const Offset(-0.04, 0)
                          : Offset.zero,
                      turns: -0.035,
                      duration: ApMotionTokens.component,
                      child: _IdentityBackdropCard(
                        color: ApColorTokens.navy,
                        alignment: Alignment(-0.62, 0),
                      ),
                    ),
                    ApMotionTransform(
                      offset: visualState == _AdultAuthVisualState.loading
                          ? const Offset(0.04, 0)
                          : Offset.zero,
                      turns: 0.035,
                      duration: ApMotionTokens.component,
                      child: _IdentityBackdropCard(
                        color: ApColorTokens.blue,
                        alignment: Alignment(0.62, 0),
                      ),
                    ),
                    Container(
                      width: 126,
                      height: 154,
                      decoration: BoxDecoration(
                        color: ApColorTokens.surface,
                        borderRadius: BorderRadius.circular(ApRadius.card),
                        border: Border.all(color: ApColorTokens.border),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: ApColorTokens.navy.withValues(alpha: 0.16),
                            blurRadius: 36,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: const _IdentityPersonMark(),
                    ),
                    Positioned(
                      right: 91,
                      bottom: 35,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ApColorTokens.surface,
                            width: 5,
                          ),
                        ),
                        child: Icon(
                          visualState == _AdultAuthVisualState.loading
                              ? Icons.more_horiz_rounded
                              : visualState == _AdultAuthVisualState.blocking
                              ? Icons.priority_high_rounded
                              : visualState == _AdultAuthVisualState.offline
                              ? Icons.wifi_off_rounded
                              : visualState == _AdultAuthVisualState.recoverable
                              ? Icons.refresh_rounded
                              : Icons.check_rounded,
                          color: ApColorTokens.surface,
                          size: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      top: 44,
                      child: _IdentitySpark(color: ApColorTokens.purple),
                    ),
                    Positioned(
                      right: 22,
                      bottom: 42,
                      child: _IdentitySpark(color: ApColorTokens.orange),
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

final class _IdentityBackdropCard extends StatelessWidget {
  const _IdentityBackdropCard({required this.color, required this.alignment});

  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: Container(
      width: 126,
      height: 112,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ApColorTokens.surface.withValues(alpha: 0.36),
        ),
      ),
      child: Align(
        alignment: const Alignment(0, 0.5),
        child: Container(
          width: 74,
          height: 4,
          decoration: BoxDecoration(
            color: ApColorTokens.surface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    ),
  );
}

final class _IdentityPersonMark extends StatelessWidget {
  const _IdentityPersonMark();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: ApColorTokens.blue,
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(height: 8),
      Container(
        width: 72,
        height: 46,
        decoration: BoxDecoration(
          color: ApColorTokens.navy,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(36),
            topRight: Radius.circular(36),
            bottomLeft: Radius.circular(14),
            bottomRight: Radius.circular(14),
          ),
        ),
      ),
    ],
  );
}

final class _IdentitySpark extends StatelessWidget {
  const _IdentitySpark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 0.78,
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

enum _AdultAuthVisualState {
  idle,
  loading,
  success,
  recoverable,
  blocking,
  offline,
}

final class _AdultAuthPresentation {
  const _AdultAuthPresentation({
    required this.visualState,
    required this.title,
    required this.message,
    required this.showForm,
    required this.loading,
    required this.primaryLabel,
    required this.resultNote,
    required this.icon,
    required this.accent,
    this.inlineNote,
  });

  final _AdultAuthVisualState visualState;
  final String title;
  final String message;
  final bool showForm;
  final bool loading;
  final String primaryLabel;
  final String resultNote;
  final IconData icon;
  final Color accent;
  final String? inlineNote;
}

_AdultAuthPresentation _presentationFor(
  AppLocalizations copy,
  AdultAuthEntryModel model,
) {
  final String defaultTitle = model.purpose == AdultAuthPurpose.login
      ? copy.adultAuthLoginTitle
      : copy.adultAuthRegisterTitle;
  final String defaultMessage = model.purpose == AdultAuthPurpose.login
      ? copy.adultAuthLoginMessage
      : copy.adultAuthRegisterMessage;
  return switch (model.screenState) {
    ApScreenLoading<AdultAuthChallengeAcknowledgement>() =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.loading,
        title: copy.adultAuthLoadingTitle,
        message: copy.adultAuthLoadingMessage,
        showForm: true,
        loading: true,
        primaryLabel: copy.adultAuthLoadingAction,
        resultNote: copy.adultAuthLoadingMessage,
        icon: Icons.more_horiz_rounded,
        accent: ApColorTokens.teal,
      ),
    ApScreenContent<AdultAuthChallengeAcknowledgement>(
      value: final AdultAuthChallengeAcknowledgement acknowledgement,
    ) =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.success,
        title: acknowledgement.method == AdultAuthMethod.passkey
            ? copy.adultAuthSuccessPasskeyTitle
            : copy.adultAuthSuccessEmailTitle,
        message: acknowledgement.method == AdultAuthMethod.passkey
            ? copy.adultAuthSuccessPasskeyMessage
            : copy.adultAuthSuccessEmailMessage,
        showForm: false,
        loading: false,
        primaryLabel: copy.adultAuthBackToEntryAction,
        resultNote: copy.adultAuthUniformResponseNote,
        icon: Icons.check_rounded,
        accent: ApColorTokens.teal,
      ),
    ApScreenRecoverableError<AdultAuthChallengeAcknowledgement>() =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.recoverable,
        title: copy.adultAuthRecoverableTitle,
        message: copy.adultAuthRecoverableMessage,
        showForm: true,
        loading: false,
        primaryLabel: copy.adultAuthRetryAction,
        resultNote: copy.adultAuthRecoverableNote,
        icon: Icons.refresh_rounded,
        accent: ApColorTokens.orange,
        inlineNote: copy.adultAuthRecoverableNote,
      ),
    ApScreenOfflineWithoutCache<AdultAuthChallengeAcknowledgement>() ||
    ApScreenOfflineWithCache<AdultAuthChallengeAcknowledgement>() =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.offline,
        title: copy.adultAuthOfflineTitle,
        message: copy.adultAuthOfflineMessage,
        showForm: false,
        loading: false,
        primaryLabel: copy.adultAuthRetryAction,
        resultNote: copy.adultAuthOfflineNote,
        icon: Icons.wifi_off_rounded,
        accent: ApColorTokens.orange,
      ),
    ApScreenBlockingError<AdultAuthChallengeAcknowledgement>() ||
    ApScreenPermissionRequired<AdultAuthChallengeAcknowledgement>() ||
    ApScreenPermissionDenied<AdultAuthChallengeAcknowledgement>() ||
    ApScreenSessionExpired<AdultAuthChallengeAcknowledgement>() ||
    ApScreenReadOnly<AdultAuthChallengeAcknowledgement>() =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.blocking,
        title: copy.adultAuthBlockingTitle,
        message: copy.adultAuthBlockingMessage,
        showForm: false,
        loading: false,
        primaryLabel: copy.adultAuthBackToEntryAction,
        resultNote: copy.adultAuthBlockingNote,
        icon: Icons.priority_high_rounded,
        accent: ApColorTokens.coral,
      ),
    ApScreenInitial<AdultAuthChallengeAcknowledgement>() ||
    ApScreenEmpty<AdultAuthChallengeAcknowledgement>() =>
      _AdultAuthPresentation(
        visualState: _AdultAuthVisualState.idle,
        title: defaultTitle,
        message: defaultMessage,
        showForm: true,
        loading: false,
        primaryLabel: copy.adultAuthPasskeyAction,
        resultNote: copy.adultAuthEmailHelper,
        icon: Icons.check_rounded,
        accent: ApColorTokens.teal,
      ),
  };
}
