import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/authentication_methods/application/authentication_methods_controller.dart';
import 'package:family_mobile/features/identity/authentication_methods/domain/authentication_methods.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AuthenticationMethodsScreen extends ConsumerStatefulWidget {
  const AuthenticationMethodsScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    super.key,
  });

  final AuthenticationMethodsContext routeContext;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onRecentAuthentication;
  final ValueChanged<AuthenticationFactorChangeReceipt?>? onCompleted;

  @override
  ConsumerState<AuthenticationMethodsScreen> createState() =>
      _AuthenticationMethodsScreenState();
}

final class _AuthenticationMethodsScreenState
    extends ConsumerState<AuthenticationMethodsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(AuthenticationMethodsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.stepUpIntentId !=
            widget.routeContext.stepUpIntentId ||
        oldWidget.routeContext.resumeEnrollment !=
            widget.routeContext.resumeEnrollment) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    final AuthenticationMethodsController controller = ref.read(
      authenticationMethodsControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    unawaited(controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final AuthenticationMethodsModel model = ref.watch(
      authenticationMethodsControllerProvider,
    );
    final AuthenticationMethodsController controller = ref.read(
      authenticationMethodsControllerProvider.notifier,
    );
    return AuthenticationMethodsView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onRetry: () => unawaited(controller.retry()),
      onReviewAddition: controller.reviewPasskeyAddition,
      onCancel: controller.cancelConfirmation,
      onRecentAuthentication: widget.onRecentAuthentication,
      onConfirmAddition: () => unawaited(controller.confirmAddPasskey()),
      onSignIn: widget.onSignIn,
      onCompleted: () => widget.onCompleted?.call(model.receipt),
    );
  }
}

enum AuthenticationMethodsVisualState {
  defaultView,
  loading,
  empty,
  success,
  recoverable,
  blocking,
  offline,
  permissionRequired,
  permissionDenied,
  sessionExpired,
  readOnly,
  confirmation,
  destructiveConfirmation,
  reducedMotion,
  largeText,
}

final class AuthenticationMethodsView extends StatelessWidget {
  const AuthenticationMethodsView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onReviewAddition,
    required this.onCancel,
    required this.onRecentAuthentication,
    required this.onConfirmAddition,
    required this.onSignIn,
    required this.onCompleted,
    this.forcedVisualState,
    super.key,
  });

  final AuthenticationMethodsModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAddition;
  final VoidCallback? onCancel;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onConfirmAddition;
  final VoidCallback? onSignIn;
  final VoidCallback? onCompleted;
  final AuthenticationMethodsVisualState? forcedVisualState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final AuthenticationMethodsVisualState visualState =
        forcedVisualState ??
        resolveAuthenticationMethodsVisualState(context, model);
    final _AuthenticationMethodsCopy visualCopy = _copyFor(
      copy,
      model,
      visualState,
    );
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width >= 600 ? 56 : 0,
                ),
                child: ApTrustSecurityHeader(
                  backSemanticLabel: copy.authenticationMethodsBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.authenticationMethodsHelpAction,
                  onBack: onBack,
                  onHelp: onHelp,
                ),
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ApStateView<AuthenticationMethodsSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<AuthenticationMethodsSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _AuthenticationMethodsBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onBack: onBack,
                        onRetry: onRetry,
                        onReviewAddition: onReviewAddition,
                        onCancel: onCancel,
                        onRecentAuthentication: onRecentAuthentication,
                        onConfirmAddition: onConfirmAddition,
                        onSignIn: onSignIn,
                        onCompleted: onCompleted,
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _AuthenticationMethodsBody extends StatelessWidget {
  const _AuthenticationMethodsBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onBack,
    required this.onRetry,
    required this.onReviewAddition,
    required this.onCancel,
    required this.onRecentAuthentication,
    required this.onConfirmAddition,
    required this.onSignIn,
    required this.onCompleted,
    super.key,
  });

  final AuthenticationMethodsModel model;
  final AuthenticationMethodsVisualState visualState;
  final _AuthenticationMethodsCopy visualCopy;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAddition;
  final VoidCallback? onCancel;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onConfirmAddition;
  final VoidCallback? onSignIn;
  final VoidCallback? onCompleted;

  bool get _protected =>
      visualState == AuthenticationMethodsVisualState.blocking ||
      visualState == AuthenticationMethodsVisualState.permissionDenied ||
      visualState == AuthenticationMethodsVisualState.sessionExpired;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _AuthenticationMethodsIntro(
        visualCopy: visualCopy,
        semanticLabel: copy.authenticationMethodsIllustrationLabel,
        success: visualState == AuthenticationMethodsVisualState.success,
        protected: _protected,
        warning:
            visualState == AuthenticationMethodsVisualState.recoverable ||
            visualState ==
                AuthenticationMethodsVisualState.destructiveConfirmation,
        reducedMotion:
            visualState == AuthenticationMethodsVisualState.reducedMotion ||
            MediaQuery.disableAnimationsOf(context),
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      _stateCard(copy),
      const SizedBox(height: ApSpacing.cardSmall),
      _AuthenticationMethodsNotice(
        message: _notice(copy, visualState),
        tone: visualState == AuthenticationMethodsVisualState.success
            ? _NoticeTone.success
            : visualState == AuthenticationMethodsVisualState.recoverable ||
                  visualState ==
                      AuthenticationMethodsVisualState.destructiveConfirmation
            ? _NoticeTone.warning
            : _NoticeTone.neutral,
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      _AuthenticationMethodsActions(
        model: model,
        visualState: visualState,
        copy: copy,
        onBack: onBack,
        onRetry: onRetry,
        onReviewAddition: onReviewAddition,
        onCancel: onCancel,
        onRecentAuthentication: onRecentAuthentication,
        onConfirmAddition: onConfirmAddition,
        onSignIn: onSignIn,
        onCompleted: onCompleted,
      ),
      const SizedBox(height: ApSpacing.cardSmall),
      Semantics(
        container: true,
        label: copy.authenticationMethodsFooter,
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.shield_outlined,
                size: 17,
                color: ApColorTokens.softInk,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  copy.authenticationMethodsFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ApColorTokens.softInk,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _stateCard(AppLocalizations copy) => switch (visualState) {
    AuthenticationMethodsVisualState.loading =>
      const _AuthenticationMethodsLoadingCard(),
    AuthenticationMethodsVisualState.empty => _AuthenticationMethodsFocusCard(
      icon: Icons.add_moderator_outlined,
      title: copy.authenticationMethodsEmptyCardTitle,
      message: copy.authenticationMethodsEmptyCardMessage,
      tone: ApColorTokens.teal,
    ),
    AuthenticationMethodsVisualState.confirmation =>
      _AuthenticationMethodsFocusCard(
        icon: Icons.fact_check_outlined,
        title: copy.authenticationMethodsConfirmationCardTitle,
        message: copy.authenticationMethodsConfirmationCardMessage,
        tone: ApColorTokens.orange,
      ),
    AuthenticationMethodsVisualState.permissionRequired =>
      _AuthenticationMethodsFocusCard(
        icon: Icons.verified_user_outlined,
        title: copy.authenticationMethodsPermissionCardTitle,
        message: copy.authenticationMethodsPermissionCardMessage,
        tone: ApColorTokens.teal,
      ),
    AuthenticationMethodsVisualState.success => _AuthenticationMethodsFocusCard(
      icon: Icons.key_rounded,
      title: copy.authenticationMethodsSuccessCardTitle,
      message: copy.authenticationMethodsSuccessCardMessage,
      tone: ApColorTokens.teal,
    ),
    AuthenticationMethodsVisualState.destructiveConfirmation =>
      _AuthenticationMethodsFocusCard(
        icon: Icons.lock_outline_rounded,
        title: copy.authenticationMethodsDestructiveTitle,
        message: copy.authenticationMethodsDestructiveMessage,
        tone: ApColorTokens.orange,
      ),
    AuthenticationMethodsVisualState.blocking ||
    AuthenticationMethodsVisualState.permissionDenied ||
    AuthenticationMethodsVisualState.sessionExpired =>
      _AuthenticationMethodsFocusCard(
        icon: Icons.shield_outlined,
        title: copy.authenticationMethodsProtectedNotice,
        message: copy.authenticationMethodsNoChangeNotice,
        tone: ApColorTokens.navy,
      ),
    AuthenticationMethodsVisualState.defaultView ||
    AuthenticationMethodsVisualState.recoverable ||
    AuthenticationMethodsVisualState.offline ||
    AuthenticationMethodsVisualState.readOnly ||
    AuthenticationMethodsVisualState.reducedMotion ||
    AuthenticationMethodsVisualState.largeText => _SupportedMethodsCard(
      copy: copy,
    ),
  };
}

final class _AuthenticationMethodsIntro extends StatelessWidget {
  const _AuthenticationMethodsIntro({
    required this.visualCopy,
    required this.semanticLabel,
    required this.success,
    required this.protected,
    required this.warning,
    required this.reducedMotion,
  });

  final _AuthenticationMethodsCopy visualCopy;
  final String semanticLabel;
  final bool success;
  final bool protected;
  final bool warning;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool stack =
          constraints.maxWidth < 280 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final double titleSize = constraints.maxWidth >= 560
          ? 36
          : constraints.maxWidth <= 340
          ? 25
          : 28;
      final Widget text = _IntroCopy(
        copy: visualCopy,
        centered: stack,
        titleSize: titleSize,
      );
      final Widget hero = SizedBox(
        width: stack ? constraints.maxWidth : 112,
        child: _PasskeyHero(
          semanticLabel: semanticLabel,
          success: success,
          protected: protected,
          warning: warning,
          reducedMotion: reducedMotion,
        ),
      );
      if (stack) {
        return Column(
          children: <Widget>[
            hero,
            const SizedBox(height: ApSpacing.cardSmall),
            text,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(child: text),
          const SizedBox(width: 4),
          hero,
        ],
      );
    },
  );
}

final class _IntroCopy extends StatelessWidget {
  const _IntroCopy({
    required this.copy,
    required this.centered,
    required this.titleSize,
  });

  final _AuthenticationMethodsCopy copy;
  final bool centered;
  final double titleSize;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          copy.overline,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.teal,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            copy.title,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: titleSize,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          copy.message,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    ),
  );
}

final class _PasskeyHero extends StatelessWidget {
  const _PasskeyHero({
    required this.semanticLabel,
    required this.success,
    required this.protected,
    required this.warning,
    required this.reducedMotion,
  });

  final String semanticLabel;
  final bool success;
  final bool protected;
  final bool warning;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final Color tone = success
        ? ApColorTokens.teal
        : warning
        ? ApColorTokens.orange
        : protected
        ? ApColorTokens.softInk
        : ApColorTokens.navy;
    final Widget illustration = SizedBox(
      height: 124,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 124,
            height: 124,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tone.withValues(alpha: 0.06),
            ),
          ),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tone.withValues(alpha: 0.2)),
            ),
          ),
          Transform.rotate(
            angle: -0.08,
            child: Container(
              width: 70,
              height: 82,
              decoration: BoxDecoration(
                color: ApColorTokens.surface,
                borderRadius: BorderRadius.circular(ApRadius.card),
                border: Border.all(color: tone.withValues(alpha: 0.3)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: tone.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                success
                    ? Icons.verified_user_rounded
                    : protected
                    ? Icons.shield_outlined
                    : Icons.key_rounded,
                size: 36,
                color: tone,
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: reducedMotion
            ? illustration
            : TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.96, end: 1),
                duration: ApMotionTokens.page,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double scale, Widget? child) =>
                    Transform.scale(scale: scale, child: child),
                child: illustration,
              ),
      ),
    );
  }
}

final class _SupportedMethodsCard extends StatelessWidget {
  const _SupportedMethodsCard({required this.copy});

  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: ApTrustIdentityFormSurface(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            copy.authenticationMethodsSupportedSectionLabel,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ApColorTokens.teal,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            copy.authenticationMethodsSupportedTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: ApColorTokens.navy),
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          _MethodRow(
            icon: Icons.key_rounded,
            title: copy.authenticationMethodsPasskeyTitle,
            message: copy.authenticationMethodsPasskeyMessage,
            status: copy.authenticationMethodsPasskeyStatus,
            tone: ApColorTokens.teal,
          ),
          const Divider(height: ApSpacing.cardLarge),
          _MethodRow(
            icon: Icons.mark_email_read_outlined,
            title: copy.authenticationMethodsEmailTitle,
            message: copy.authenticationMethodsEmailMessage,
            status: copy.authenticationMethodsEmailStatus,
            tone: ApColorTokens.navy,
          ),
        ],
      ),
    ),
  );
}

final class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.icon,
    required this.title,
    required this.message,
    required this.status,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String message;
  final String status;
  final Color tone;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool reflow =
          constraints.maxWidth < 330 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget details = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 2),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
      );
      final Widget pill = DecoratedBox(
        decoration: BoxDecoration(
          color: tone.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(
            status,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tone,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      return Semantics(
        container: true,
        label: '$title. $status. $message',
        child: ExcludeSemantics(
          child: reflow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _MethodIcon(icon: icon, tone: tone),
                        const SizedBox(width: ApSpacing.cardSmall),
                        Expanded(child: details),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 48 + ApSpacing.cardSmall,
                      ),
                      child: pill,
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _MethodIcon(icon: icon, tone: tone),
                    const SizedBox(width: ApSpacing.cardSmall),
                    Expanded(child: details),
                    const SizedBox(width: 8),
                    pill,
                  ],
                ),
        ),
      );
    },
  );
}

final class _MethodIcon extends StatelessWidget {
  const _MethodIcon({required this.icon, required this.tone});

  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: tone.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
    child: Icon(icon, color: tone),
  );
}

final class _AuthenticationMethodsFocusCard extends StatelessWidget {
  const _AuthenticationMethodsFocusCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color tone;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$title. $message',
    child: ExcludeSemantics(
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _MethodIcon(icon: icon, tone: tone),
            const SizedBox(width: ApSpacing.cardSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: ApColorTokens.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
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
  );
}

final class _AuthenticationMethodsLoadingCard extends StatelessWidget {
  const _AuthenticationMethodsLoadingCard();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ApTrustIdentityFormSurface(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: ApColorTokens.border,
                  borderRadius: BorderRadius.circular(ApRadius.input),
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              const Expanded(child: _Skeleton(width: 180)),
            ],
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          const _Skeleton(width: 240),
          const SizedBox(height: 10),
          const _Skeleton(width: 210),
          const SizedBox(height: 10),
          const _Skeleton(width: 260),
        ],
      ),
    ),
  );
}

final class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Container(
    height: 10,
    width: width,
    decoration: BoxDecoration(
      color: ApColorTokens.border,
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
  );
}

enum _NoticeTone { neutral, warning, success }

final class _AuthenticationMethodsNotice extends StatelessWidget {
  const _AuthenticationMethodsNotice({
    required this.message,
    required this.tone,
  });

  final String message;
  final _NoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (tone) {
      _NoticeTone.neutral => ApColorTokens.blue,
      _NoticeTone.warning => ApColorTokens.orange,
      _NoticeTone.success => ApColorTokens.teal,
    };
    if (tone == _NoticeTone.neutral) {
      return Semantics(
        container: true,
        label: message,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: color.withValues(alpha: 0.24)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApSpacing.cardSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  tone == _NoticeTone.success
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  color: color,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
                    ),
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

final class _AuthenticationMethodsActions extends StatelessWidget {
  const _AuthenticationMethodsActions({
    required this.model,
    required this.visualState,
    required this.copy,
    required this.onBack,
    required this.onRetry,
    required this.onReviewAddition,
    required this.onCancel,
    required this.onRecentAuthentication,
    required this.onConfirmAddition,
    required this.onSignIn,
    required this.onCompleted,
  });

  final AuthenticationMethodsModel model;
  final AuthenticationMethodsVisualState visualState;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewAddition;
  final VoidCallback? onCancel;
  final VoidCallback? onRecentAuthentication;
  final VoidCallback? onConfirmAddition;
  final VoidCallback? onSignIn;
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) {
    final bool busy =
        model.operation == AuthenticationMethodsOperation.addFactor;
    final AuthenticationMethodsFailureReason? reason = model.failureReason;
    final Widget? primary = switch (visualState) {
      AuthenticationMethodsVisualState.defaultView ||
      AuthenticationMethodsVisualState.empty ||
      AuthenticationMethodsVisualState.reducedMotion ||
      AuthenticationMethodsVisualState.largeText
          when model.lastKnown?.canRequestChange == true =>
        ApPrimaryButton(
          label: copy.authenticationMethodsAddAction,
          onPressed: onReviewAddition,
        ),
      AuthenticationMethodsVisualState.confirmation => ApPrimaryButton(
        label: copy.authenticationMethodsContinueAction,
        onPressed: onRecentAuthentication,
      ),
      AuthenticationMethodsVisualState.permissionRequired => ApPrimaryButton(
        label: copy.authenticationMethodsDeviceContinueAction,
        onPressed: onConfirmAddition,
        loading: busy,
        loadingSemanticLabel: copy.authenticationMethodsWorkingLabel,
      ),
      AuthenticationMethodsVisualState.success => ApPrimaryButton(
        label: copy.authenticationMethodsDoneAction,
        onPressed: onCompleted,
      ),
      AuthenticationMethodsVisualState.recoverable
          when reason ==
              AuthenticationMethodsFailureReason.recentAuthenticationRequired =>
        ApPrimaryButton(
          label: copy.authenticationMethodsVerifyAction,
          onPressed: onRecentAuthentication,
        ),
      AuthenticationMethodsVisualState.recoverable
          when reason == AuthenticationMethodsFailureReason.staleVersion =>
        ApPrimaryButton(
          label: copy.authenticationMethodsReloadAction,
          onPressed: onRetry,
        ),
      AuthenticationMethodsVisualState.recoverable ||
      AuthenticationMethodsVisualState.offline => ApPrimaryButton(
        label: copy.authenticationMethodsRetryAction,
        onPressed: onRetry,
      ),
      AuthenticationMethodsVisualState.sessionExpired => ApPrimaryButton(
        label: copy.authenticationMethodsSignInAction,
        onPressed: onSignIn,
      ),
      AuthenticationMethodsVisualState.loading ||
      AuthenticationMethodsVisualState.blocking ||
      AuthenticationMethodsVisualState.permissionDenied ||
      AuthenticationMethodsVisualState.readOnly ||
      AuthenticationMethodsVisualState.destructiveConfirmation ||
      AuthenticationMethodsVisualState.defaultView ||
      AuthenticationMethodsVisualState.empty ||
      AuthenticationMethodsVisualState.reducedMotion ||
      AuthenticationMethodsVisualState.largeText => null,
    };
    final bool cancellable =
        visualState == AuthenticationMethodsVisualState.confirmation ||
        visualState == AuthenticationMethodsVisualState.permissionRequired;
    final String secondaryLabel = cancellable
        ? copy.authenticationMethodsCancelAction
        : copy.authenticationMethodsBackAction;
    final VoidCallback? secondaryAction = cancellable ? onCancel : onBack;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 420 && primary != null) {
          return Row(
            children: <Widget>[
              Expanded(
                child: ApSecondaryButton(
                  label: secondaryLabel,
                  onPressed: secondaryAction,
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(child: primary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (primary != null) primary,
            if (primary != null) const SizedBox(height: ApSpacing.cardSmall),
            ApSecondaryButton(
              label: secondaryLabel,
              onPressed: secondaryAction,
            ),
          ],
        );
      },
    );
  }
}

AuthenticationMethodsVisualState resolveAuthenticationMethodsVisualState(
  BuildContext context,
  AuthenticationMethodsModel model,
) {
  if (model.step == AuthenticationMethodsStep.success) {
    return AuthenticationMethodsVisualState.success;
  }
  if (model.step == AuthenticationMethodsStep.destructiveConfirmation) {
    return AuthenticationMethodsVisualState.destructiveConfirmation;
  }
  if (model.step == AuthenticationMethodsStep.confirmation) {
    return AuthenticationMethodsVisualState.confirmation;
  }
  if (model.step == AuthenticationMethodsStep.permissionRequired) {
    return AuthenticationMethodsVisualState.permissionRequired;
  }
  final AuthenticationMethodsVisualState state = switch (model.screenState) {
    ApScreenLoading<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.loading,
    ApScreenEmpty<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.empty,
    ApScreenRecoverableError<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.recoverable,
    ApScreenBlockingError<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.blocking,
    ApScreenOfflineWithCache<AuthenticationMethodsSnapshot>() ||
    ApScreenOfflineWithoutCache<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.offline,
    ApScreenPermissionRequired<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.permissionRequired,
    ApScreenPermissionDenied<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.permissionDenied,
    ApScreenSessionExpired<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.sessionExpired,
    ApScreenReadOnly<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.readOnly,
    ApScreenInitial<AuthenticationMethodsSnapshot>() ||
    ApScreenContent<AuthenticationMethodsSnapshot>() =>
      AuthenticationMethodsVisualState.defaultView,
  };
  if (state != AuthenticationMethodsVisualState.defaultView) {
    return state;
  }
  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
    return AuthenticationMethodsVisualState.largeText;
  }
  if (MediaQuery.disableAnimationsOf(context)) {
    return AuthenticationMethodsVisualState.reducedMotion;
  }
  return state;
}

final class _AuthenticationMethodsCopy {
  const _AuthenticationMethodsCopy({
    required this.overline,
    required this.title,
    required this.message,
  });

  final String overline;
  final String title;
  final String message;
}

_AuthenticationMethodsCopy _copyFor(
  AppLocalizations copy,
  AuthenticationMethodsModel model,
  AuthenticationMethodsVisualState state,
) => switch (state) {
  AuthenticationMethodsVisualState.loading => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsLoadingOverline,
    title: copy.authenticationMethodsLoadingTitle,
    message: copy.authenticationMethodsLoadingMessage,
  ),
  AuthenticationMethodsVisualState.empty => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsEmptyOverline,
    title: copy.authenticationMethodsEmptyTitle,
    message: copy.authenticationMethodsEmptyMessage,
  ),
  AuthenticationMethodsVisualState.success => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsSuccessOverline,
    title: copy.authenticationMethodsSuccessTitle,
    message: copy.authenticationMethodsSuccessMessage,
  ),
  AuthenticationMethodsVisualState.recoverable => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsRecoverableOverline,
    title:
        model.failureReason ==
            AuthenticationMethodsFailureReason.recentAuthenticationRequired
        ? copy.authenticationMethodsRecentAuthTitle
        : model.failureReason == AuthenticationMethodsFailureReason.staleVersion
        ? copy.authenticationMethodsStaleTitle
        : copy.authenticationMethodsRecoverableTitle,
    message:
        model.failureReason ==
            AuthenticationMethodsFailureReason.recentAuthenticationRequired
        ? copy.authenticationMethodsRecentAuthMessage
        : model.failureReason == AuthenticationMethodsFailureReason.staleVersion
        ? copy.authenticationMethodsStaleMessage
        : copy.authenticationMethodsRecoverableMessage,
  ),
  AuthenticationMethodsVisualState.blocking => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsBlockingOverline,
    title: copy.authenticationMethodsBlockingTitle,
    message: copy.authenticationMethodsBlockingMessage,
  ),
  AuthenticationMethodsVisualState.offline => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsOfflineOverline,
    title: copy.authenticationMethodsOfflineTitle,
    message: copy.authenticationMethodsOfflineMessage,
  ),
  AuthenticationMethodsVisualState.permissionRequired =>
    _AuthenticationMethodsCopy(
      overline: copy.authenticationMethodsPermissionOverline,
      title: copy.authenticationMethodsPermissionTitle,
      message: copy.authenticationMethodsPermissionMessage,
    ),
  AuthenticationMethodsVisualState.permissionDenied =>
    _AuthenticationMethodsCopy(
      overline: copy.authenticationMethodsDeniedOverline,
      title: copy.authenticationMethodsDeniedTitle,
      message: copy.authenticationMethodsDeniedMessage,
    ),
  AuthenticationMethodsVisualState.sessionExpired => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsExpiredOverline,
    title: copy.authenticationMethodsExpiredTitle,
    message: copy.authenticationMethodsExpiredMessage,
  ),
  AuthenticationMethodsVisualState.readOnly => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsReadOnlyOverline,
    title: copy.authenticationMethodsReadOnlyTitle,
    message: copy.authenticationMethodsReadOnlyMessage,
  ),
  AuthenticationMethodsVisualState.confirmation => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsConfirmationOverline,
    title: copy.authenticationMethodsConfirmationTitle,
    message: copy.authenticationMethodsConfirmationMessage,
  ),
  AuthenticationMethodsVisualState.destructiveConfirmation =>
    _AuthenticationMethodsCopy(
      overline: copy.authenticationMethodsDestructiveOverline,
      title: copy.authenticationMethodsDestructiveTitle,
      message: copy.authenticationMethodsDestructiveMessage,
    ),
  AuthenticationMethodsVisualState.reducedMotion => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsOverline,
    title: copy.authenticationMethodsTitle,
    message: copy.authenticationMethodsReducedMotionMessage,
  ),
  AuthenticationMethodsVisualState.largeText => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsOverline,
    title: copy.authenticationMethodsTitle,
    message: copy.authenticationMethodsLargeTextMessage,
  ),
  AuthenticationMethodsVisualState.defaultView => _AuthenticationMethodsCopy(
    overline: copy.authenticationMethodsOverline,
    title: copy.authenticationMethodsTitle,
    message: copy.authenticationMethodsMessage,
  ),
};

String _notice(AppLocalizations copy, AuthenticationMethodsVisualState state) =>
    switch (state) {
      AuthenticationMethodsVisualState.success =>
        copy.authenticationMethodsSuccessNotice,
      AuthenticationMethodsVisualState.offline =>
        copy.authenticationMethodsOfflineNotice,
      AuthenticationMethodsVisualState.blocking ||
      AuthenticationMethodsVisualState.permissionDenied ||
      AuthenticationMethodsVisualState.sessionExpired =>
        copy.authenticationMethodsProtectedNotice,
      AuthenticationMethodsVisualState.confirmation =>
        copy.authenticationMethodsConfirmationNotice,
      AuthenticationMethodsVisualState.permissionRequired =>
        copy.authenticationMethodsPermissionNotice,
      AuthenticationMethodsVisualState.destructiveConfirmation =>
        copy.authenticationMethodsRemovalUnavailableNotice,
      AuthenticationMethodsVisualState.loading ||
      AuthenticationMethodsVisualState.empty ||
      AuthenticationMethodsVisualState.defaultView ||
      AuthenticationMethodsVisualState.recoverable ||
      AuthenticationMethodsVisualState.readOnly ||
      AuthenticationMethodsVisualState.reducedMotion ||
      AuthenticationMethodsVisualState.largeText =>
        copy.authenticationMethodsNoChangeNotice,
    };
