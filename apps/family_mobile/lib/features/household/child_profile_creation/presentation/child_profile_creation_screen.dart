import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/child_profile_creation/application/child_profile_creation_controller.dart';
import 'package:family_mobile/features/household/child_profile_creation/domain/child_profile_creation.dart';
import 'package:family_mobile/features/household/presentation/child_profile_minimal_fields.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class ChildProfileCreationScreen extends ConsumerStatefulWidget {
  const ChildProfileCreationScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onCompleted,
    super.key,
  });

  final ChildProfileCreationContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final ValueChanged<ChildProfileCreationReceipt> onCompleted;

  @override
  ConsumerState<ChildProfileCreationScreen> createState() =>
      _ChildProfileCreationScreenState();
}

final class _ChildProfileCreationScreenState
    extends ConsumerState<ChildProfileCreationScreen> {
  late final TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(ChildProfileCreationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      _begin();
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    _nicknameController.clear();
    ref
        .read(childProfileCreationControllerProvider.notifier)
        .begin(widget.routeContext);
  }

  @override
  Widget build(BuildContext context) {
    final ChildProfileCreationModel model = ref.watch(
      childProfileCreationControllerProvider,
    );
    final ChildProfileCreationController controller = ref.read(
      childProfileCreationControllerProvider.notifier,
    );
    final _ChildProfileVisualState visualState = _resolveVisualState(
      context,
      model,
    );
    final ChildProfileCreationReceipt? receipt = switch (model.screenState) {
      ApScreenContent<ChildProfileCreationReceipt>(:final value) => value,
      _ => null,
    };

    return ChildProfileCreationView(
      model: model,
      nicknameController: _nicknameController,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onNicknameChanged: controller.updateNickname,
      onAgeChanged: controller.updateAgeBand,
      onLanguageChanged: controller.updateLanguageMode,
      onPrimary: switch (visualState) {
        _ChildProfileVisualState.standard ||
        _ChildProfileVisualState.reducedMotion ||
        _ChildProfileVisualState.largeText =>
          model.canReview ? controller.review : null,
        _ChildProfileVisualState.minimumData =>
          model.canReview ? controller.review : null,
        _ChildProfileVisualState.confirmation => () async {
          await controller.submit();
        },
        _ChildProfileVisualState.success =>
          receipt == null ? widget.onBack : () => widget.onCompleted(receipt),
        _ChildProfileVisualState.recoverable ||
        _ChildProfileVisualState.offline => () {
          unawaited(controller.retry());
        },
        _ChildProfileVisualState.blocking ||
        _ChildProfileVisualState.permissionDenied => widget.onBack,
        _ChildProfileVisualState.sessionExpired => widget.onSignIn,
        _ChildProfileVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        _ChildProfileVisualState.confirmation => controller.edit,
        _ChildProfileVisualState.blocking ||
        _ChildProfileVisualState.permissionDenied => widget.onHelp,
        _ => widget.onBack,
      },
    );
  }
}

final class ChildProfileCreationView extends StatelessWidget {
  const ChildProfileCreationView({
    required this.model,
    required this.nicknameController,
    required this.onBack,
    required this.onHelp,
    required this.onNicknameChanged,
    required this.onAgeChanged,
    required this.onLanguageChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final ChildProfileCreationModel model;
  final TextEditingController nicknameController;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<ChildAgeBand?>? onAgeChanged;
  final ValueChanged<ChildLanguageMode?>? onLanguageChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _ChildProfileVisualState visualState = _resolveVisualState(
      context,
      model,
    );
    final _ChildProfileVisualCopy visualCopy = _visualCopy(
      copy,
      visualState,
      model,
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
                child: ApTrustHouseholdHeader(
                  backSemanticLabel: copy.childProfileCreationBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.childProfileCreationHelpAction,
                  onBack: onBack,
                  onHelp: onHelp,
                ),
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ApStateView<ChildProfileCreationReceipt>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<ChildProfileCreationReceipt> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _ChildProfileCreationBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        nicknameController: nicknameController,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onNicknameChanged: onNicknameChanged,
                        onAgeChanged: onAgeChanged,
                        onLanguageChanged: onLanguageChanged,
                        onPrimary: onPrimary,
                        onSecondary: onSecondary,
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

final class _ChildProfileCreationBody extends StatelessWidget {
  const _ChildProfileCreationBody({
    required this.model,
    required this.nicknameController,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onNicknameChanged,
    required this.onAgeChanged,
    required this.onLanguageChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final ChildProfileCreationModel model;
  final TextEditingController nicknameController;
  final _ChildProfileVisualState visualState;
  final _ChildProfileVisualCopy visualCopy;
  final AppLocalizations copy;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<ChildAgeBand?>? onAgeChanged;
  final ValueChanged<ChildLanguageMode?>? onLanguageChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _showForm =>
      visualState == _ChildProfileVisualState.standard ||
      visualState == _ChildProfileVisualState.reducedMotion ||
      visualState == _ChildProfileVisualState.largeText ||
      visualState == _ChildProfileVisualState.minimumData ||
      visualState == _ChildProfileVisualState.loading ||
      visualState == _ChildProfileVisualState.offline;

  bool get _showSummary =>
      visualState == _ChildProfileVisualState.confirmation ||
      visualState == _ChildProfileVisualState.success ||
      visualState == _ChildProfileVisualState.recoverable;

  bool get _fieldsLocked =>
      visualState == _ChildProfileVisualState.loading ||
      visualState == _ChildProfileVisualState.offline;

  @override
  Widget build(BuildContext context) {
    final ChildProfileDraft draft = _draftForPresentation(model);
    return Semantics(
      container: true,
      label: copy.childProfileCreationStageLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ChildProfileIntro(
            visualCopy: visualCopy,
            illustrationLabel: copy.childProfileCreationIllustrationLabel,
            loading: visualState == _ChildProfileVisualState.loading,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          if (_showForm)
            ChildProfileMinimalFieldsForm(
              draft: draft,
              nicknameController: nicknameController,
              locked: _fieldsLocked,
              showValidation:
                  visualState == _ChildProfileVisualState.minimumData,
              fieldIssues: model.fieldIssues,
              onNicknameChanged: onNicknameChanged,
              onAgeChanged: onAgeChanged,
              onLanguageChanged: onLanguageChanged,
            )
          else if (_showSummary)
            ChildProfileMinimalSummary(
              draft: draft,
              semanticLabel: copy.childProfileCreationSummaryLabel,
              footnote: copy.childProfileCreationPrivacyLine,
            )
          else
            _ChildProfileResult(
              title: visualCopy.noticeTitle,
              message: visualCopy.noticeMessage,
              tone: visualCopy.tone,
            ),
          const SizedBox(height: ApSpacing.cardSmall),
          if (_showForm || _showSummary)
            _ChildProfileNotice(
              title: visualCopy.noticeTitle,
              message: visualCopy.noticeMessage,
              tone: visualCopy.tone,
              loading: visualState == _ChildProfileVisualState.loading,
              announce:
                  visualState != _ChildProfileVisualState.standard &&
                  visualState != _ChildProfileVisualState.reducedMotion &&
                  visualState != _ChildProfileVisualState.largeText,
            ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApPrimaryButton(
            label: visualCopy.primaryAction,
            onPressed: onPrimary,
            loading: visualState == _ChildProfileVisualState.loading,
            loadingSemanticLabel: copy.childProfileCreationCreatingAction,
            trailingIcon: visualState == _ChildProfileVisualState.loading
                ? null
                : Icons.arrow_forward_rounded,
            minimumHeight: 54,
          ),
          ApTertiaryButton(
            label: visualCopy.secondaryAction,
            onPressed: onSecondary,
          ),
          Text(
            visualCopy.footnote,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
      ),
    );
  }
}

final class _ChildProfileIntro extends StatelessWidget {
  const _ChildProfileIntro({
    required this.visualCopy,
    required this.illustrationLabel,
    required this.loading,
  });

  final _ChildProfileVisualCopy visualCopy;
  final String illustrationLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool narrow = constraints.maxWidth < 300;
      final Widget signal = _ChildProfileSignal(
        semanticLabel: illustrationLabel,
        loading: loading,
      );
      final Widget text = _ChildProfileHeading(visualCopy: visualCopy);
      if (narrow) {
        return Column(
          children: <Widget>[
            signal,
            const SizedBox(height: ApSpacing.cardSmall),
            text,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          signal,
          const SizedBox(width: ApSpacing.cardSmall),
          Expanded(child: text),
        ],
      );
    },
  );
}

final class _ChildProfileHeading extends StatelessWidget {
  const _ChildProfileHeading({required this.visualCopy});

  final _ChildProfileVisualCopy visualCopy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        visualCopy.overline,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: ApColorTokens.teal,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
      const SizedBox(height: ApSpacing.cardSmall / 2),
      Semantics(
        header: true,
        child: Text(
          visualCopy.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: ApColorTokens.navy,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: ApSpacing.cardSmall / 2),
      Text(
        visualCopy.message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
      ),
    ],
  );
}

final class _ChildProfileSignal extends StatelessWidget {
  const _ChildProfileSignal({
    required this.semanticLabel,
    required this.loading,
  });

  final String semanticLabel;
  final bool loading;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: SizedBox(
        width: 92,
        height: 108,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ApMotionTransform(
              offset: Offset.zero,
              turns: loading ? 0.04 : 0,
              duration: ApMotionTokens.page,
              child: Transform.rotate(
                angle: -0.18,
                child: Container(
                  width: 91,
                  height: 53,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: ApColorTokens.teal.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ),
            Transform.rotate(
              angle: 0.22,
              child: Container(
                width: 66,
                height: 96,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: ApColorTokens.blue.withValues(alpha: 0.24),
                  ),
                ),
              ),
            ),
            Container(
              width: 58,
              height: 72,
              decoration: BoxDecoration(
                color: ApColorTokens.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: ApColorTokens.border),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: ApColorTokens.navy.withValues(alpha: 0.13),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Icon(
                Icons.person_rounded,
                color: ApColorTokens.navy,
                size: 38,
              ),
            ),
            Positioned(
              top: 16,
              right: 5,
              child: Transform.rotate(
                angle: 0.78,
                child: Container(
                  width: 7,
                  height: 7,
                  color: ApColorTokens.orange,
                ),
              ),
            ),
            Positioned(
              bottom: 17,
              left: 7,
              child: Transform.rotate(
                angle: 0.78,
                child: Container(
                  width: 6,
                  height: 6,
                  color: ApColorTokens.purple,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _ChildProfileNotice extends StatelessWidget {
  const _ChildProfileNotice({
    required this.title,
    required this.message,
    required this.tone,
    required this.loading,
    required this.announce,
  });

  final String title;
  final String message;
  final _ChildProfileTone tone;
  final bool loading;
  final bool announce;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: announce,
    label: '$title. $message',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _toneColor(tone).withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(ApRadius.input),
          border: Border.all(color: _toneColor(tone).withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(ApSpacing.cardSmall),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox.square(
                dimension: 32,
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(7),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(_toneIcon(tone), color: _toneColor(tone), size: 23),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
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
    ),
  );
}

final class _ChildProfileResult extends StatelessWidget {
  const _ChildProfileResult({
    required this.title,
    required this.message,
    required this.tone,
  });

  final String title;
  final String message;
  final _ChildProfileTone tone;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: '$title. $message',
    child: ExcludeSemantics(
      child: ApTrustIdentityFormSurface(
        child: Column(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _toneColor(tone).withValues(alpha: 0.1),
              ),
              child: Icon(_toneIcon(tone), color: _toneColor(tone)),
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: ApSpacing.cardSmall / 2),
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

enum _ChildProfileVisualState {
  standard,
  loading,
  success,
  minimumData,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  confirmation,
  reducedMotion,
  largeText,
}

enum _ChildProfileTone { neutral, success, warning, error }

final class _ChildProfileVisualCopy {
  const _ChildProfileVisualCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.noticeTitle,
    required this.noticeMessage,
    required this.primaryAction,
    required this.secondaryAction,
    required this.footnote,
    required this.tone,
  });

  final String overline;
  final String title;
  final String message;
  final String noticeTitle;
  final String noticeMessage;
  final String primaryAction;
  final String secondaryAction;
  final String footnote;
  final _ChildProfileTone tone;
}

_ChildProfileVisualState _resolveVisualState(
  BuildContext context,
  ChildProfileCreationModel model,
) {
  if (model.step == ChildProfileCreationStep.success) {
    return _ChildProfileVisualState.success;
  }
  if (model.step == ChildProfileCreationStep.confirmation &&
      model.screenState is ApScreenInitial<ChildProfileCreationReceipt>) {
    return _ChildProfileVisualState.confirmation;
  }
  return switch (model.screenState) {
    ApScreenLoading<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.loading,
    ApScreenContent<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.success,
    ApScreenRecoverableError<ChildProfileCreationReceipt>() =>
      model.failureReason == ChildProfileCreationFailureReason.minimumData
          ? _ChildProfileVisualState.minimumData
          : _ChildProfileVisualState.recoverable,
    ApScreenBlockingError<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.blocking,
    ApScreenOfflineWithCache<ChildProfileCreationReceipt>() ||
    ApScreenOfflineWithoutCache<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.offline,
    ApScreenPermissionDenied<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.permissionDenied,
    ApScreenSessionExpired<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.sessionExpired,
    ApScreenInitial<ChildProfileCreationReceipt>() =>
      MediaQuery.textScalerOf(context).scale(1) >= 1.7
          ? _ChildProfileVisualState.largeText
          : MediaQuery.disableAnimationsOf(context)
          ? _ChildProfileVisualState.reducedMotion
          : _ChildProfileVisualState.standard,
    ApScreenEmpty<ChildProfileCreationReceipt>() ||
    ApScreenPermissionRequired<ChildProfileCreationReceipt>() ||
    ApScreenReadOnly<ChildProfileCreationReceipt>() =>
      _ChildProfileVisualState.blocking,
  };
}

_ChildProfileVisualCopy _visualCopy(
  AppLocalizations copy,
  _ChildProfileVisualState state,
  ChildProfileCreationModel model,
) {
  final String nickname = _draftForPresentation(model).nickname.trim();
  return switch (state) {
    _ChildProfileVisualState.standard => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationDefaultOverline,
      title: copy.childProfileCreationDefaultTitle,
      message: copy.childProfileCreationDefaultMessage,
      noticeTitle: copy.childProfileCreationDefaultNoticeTitle,
      noticeMessage: copy.childProfileCreationDefaultNoticeMessage,
      primaryAction: copy.childProfileCreationCreateAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationNoAccountFootnote,
      tone: _ChildProfileTone.neutral,
    ),
    _ChildProfileVisualState.reducedMotion => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationDefaultOverline,
      title: copy.childProfileCreationDefaultTitle,
      message: copy.childProfileCreationDefaultMessage,
      noticeTitle: copy.childProfileCreationReducedMotionNoticeTitle,
      noticeMessage: copy.childProfileCreationReducedMotionNoticeMessage,
      primaryAction: copy.childProfileCreationCreateAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationNoAccountFootnote,
      tone: _ChildProfileTone.neutral,
    ),
    _ChildProfileVisualState.largeText => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationDefaultOverline,
      title: copy.childProfileCreationDefaultTitle,
      message: copy.childProfileCreationDefaultMessage,
      noticeTitle: copy.childProfileCreationLargeTextNoticeTitle,
      noticeMessage: copy.childProfileCreationLargeTextNoticeMessage,
      primaryAction: copy.childProfileCreationCreateAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationNoAccountFootnote,
      tone: _ChildProfileTone.neutral,
    ),
    _ChildProfileVisualState.loading => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationLoadingOverline,
      title: copy.childProfileCreationLoadingTitle,
      message: copy.childProfileCreationLoadingMessage,
      noticeTitle: copy.childProfileCreationLoadingNoticeTitle,
      noticeMessage: copy.childProfileCreationLoadingNoticeMessage,
      primaryAction: copy.childProfileCreationCreatingAction,
      secondaryAction: copy.childProfileCreationBackAction,
      footnote: copy.childProfileCreationNoAccountFootnote,
      tone: _ChildProfileTone.neutral,
    ),
    _ChildProfileVisualState.success => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationSuccessOverline,
      title: copy.childProfileCreationSuccessTitle(
        nickname.isEmpty ? copy.childProfileCreationGenericChildName : nickname,
      ),
      message: copy.childProfileCreationSuccessMessage,
      noticeTitle: copy.childProfileCreationSuccessNoticeTitle,
      noticeMessage: copy.childProfileCreationSuccessNoticeMessage,
      primaryAction: copy.childProfileCreationContinueAction,
      secondaryAction: copy.childProfileCreationHouseholdAction,
      footnote: copy.childProfileCreationSuccessFootnote,
      tone: _ChildProfileTone.success,
    ),
    _ChildProfileVisualState.minimumData => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationMinimumOverline,
      title: copy.childProfileCreationMinimumTitle,
      message: copy.childProfileCreationMinimumMessage,
      noticeTitle: copy.childProfileCreationOfflineNoticeTitle,
      noticeMessage: copy.childProfileCreationDefaultNoticeMessage,
      primaryAction: copy.childProfileCreationCreateAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationNoAccountFootnote,
      tone: _ChildProfileTone.warning,
    ),
    _ChildProfileVisualState.recoverable => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationRecoverableOverline,
      title: copy.childProfileCreationRecoverableTitle,
      message: copy.childProfileCreationRecoverableMessage,
      noticeTitle: copy.childProfileCreationRecoverableNoticeTitle,
      noticeMessage: copy.childProfileCreationRecoverableNoticeMessage,
      primaryAction: copy.childProfileCreationRetryAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationSafeFootnote,
      tone: _ChildProfileTone.warning,
    ),
    _ChildProfileVisualState.blocking => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationBlockingOverline,
      title: copy.childProfileCreationBlockingTitle,
      message: copy.childProfileCreationBlockingMessage,
      noticeTitle: copy.childProfileCreationBlockingNoticeTitle,
      noticeMessage: copy.childProfileCreationBlockingNoticeMessage,
      primaryAction: copy.childProfileCreationHouseholdAction,
      secondaryAction: copy.childProfileCreationHelpAction,
      footnote: copy.childProfileCreationSafeFootnote,
      tone: _ChildProfileTone.error,
    ),
    _ChildProfileVisualState.offline => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationOfflineOverline,
      title: copy.childProfileCreationOfflineTitle,
      message: copy.childProfileCreationOfflineMessage,
      noticeTitle: copy.childProfileCreationOfflineNoticeTitle,
      noticeMessage: copy.childProfileCreationOfflineNoticeMessage,
      primaryAction: copy.childProfileCreationReconnectAction,
      secondaryAction: copy.childProfileCreationLaterAction,
      footnote: copy.childProfileCreationSafeFootnote,
      tone: _ChildProfileTone.warning,
    ),
    _ChildProfileVisualState.permissionDenied => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationDeniedOverline,
      title: copy.childProfileCreationDeniedTitle,
      message: copy.childProfileCreationDeniedMessage,
      noticeTitle: copy.childProfileCreationDeniedNoticeTitle,
      noticeMessage: copy.childProfileCreationDeniedNoticeMessage,
      primaryAction: copy.childProfileCreationHouseholdAction,
      secondaryAction: copy.childProfileCreationHelpAction,
      footnote: copy.childProfileCreationSafeFootnote,
      tone: _ChildProfileTone.error,
    ),
    _ChildProfileVisualState.sessionExpired => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationExpiredOverline,
      title: copy.childProfileCreationExpiredTitle,
      message: copy.childProfileCreationExpiredMessage,
      noticeTitle: copy.childProfileCreationExpiredNoticeTitle,
      noticeMessage: copy.childProfileCreationExpiredNoticeMessage,
      primaryAction: copy.childProfileCreationSignInAction,
      secondaryAction: copy.childProfileCreationBackAction,
      footnote: copy.childProfileCreationSafeFootnote,
      tone: _ChildProfileTone.neutral,
    ),
    _ChildProfileVisualState.confirmation => _ChildProfileVisualCopy(
      overline: copy.childProfileCreationConfirmationOverline,
      title: copy.childProfileCreationConfirmationTitle,
      message: copy.childProfileCreationConfirmationMessage,
      noticeTitle: copy.childProfileCreationConfirmationNoticeTitle,
      noticeMessage: copy.childProfileCreationConfirmationNoticeMessage,
      primaryAction: copy.childProfileCreationCreateAction,
      secondaryAction: copy.childProfileCreationEditAction,
      footnote: copy.childProfileCreationPrivacyLine,
      tone: _ChildProfileTone.neutral,
    ),
  };
}

ChildProfileDraft _draftForPresentation(ChildProfileCreationModel model) {
  return switch (model.screenState) {
    ApScreenContent<ChildProfileCreationReceipt>(:final value) =>
      ChildProfileDraft(
        nickname: value.nickname ?? '',
        ageBand: value.ageBand,
        languageMode: value.languageMode,
      ),
    _ => model.draft,
  };
}

Color _toneColor(_ChildProfileTone tone) => switch (tone) {
  _ChildProfileTone.neutral => ApColorTokens.navy,
  _ChildProfileTone.success => ApColorTokens.teal,
  _ChildProfileTone.warning => ApColorTokens.orange,
  _ChildProfileTone.error => ApColorTokens.coral,
};

IconData _toneIcon(_ChildProfileTone tone) => switch (tone) {
  _ChildProfileTone.neutral => Icons.info_outline_rounded,
  _ChildProfileTone.success => Icons.check_rounded,
  _ChildProfileTone.warning => Icons.priority_high_rounded,
  _ChildProfileTone.error => Icons.lock_outline_rounded,
};
