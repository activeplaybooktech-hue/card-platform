import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/child_profile_management/application/child_profile_management_controller.dart';
import 'package:family_mobile/features/household/child_profile_management/domain/child_profile_management.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/presentation/child_profile_minimal_fields.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class ChildProfileManagementScreen extends ConsumerStatefulWidget {
  const ChildProfileManagementScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCompleted,
    super.key,
  });

  final ChildProfileManagementContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final VoidCallback onRecentAuthentication;
  final ValueChanged<ChildProfileSnapshot> onCompleted;

  @override
  ConsumerState<ChildProfileManagementScreen> createState() =>
      _ChildProfileManagementScreenState();
}

final class _ChildProfileManagementScreenState
    extends ConsumerState<ChildProfileManagementScreen> {
  late final TextEditingController _nicknameController;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_begin()));
  }

  @override
  void didUpdateWidget(ChildProfileManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      unawaited(_begin());
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    if (!mounted) {
      return;
    }
    final ChildProfileManagementController controller = ref.read(
      childProfileManagementControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    final ChildProfileSnapshot? snapshot = await controller.load();
    if (snapshot != null && mounted) {
      _syncNickname(snapshot);
    }
  }

  void _syncNickname(ChildProfileSnapshot snapshot) {
    final String value = snapshot.nickname ?? '';
    if (_nicknameController.text != value) {
      _nicknameController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ChildProfileManagementModel model = ref.watch(
      childProfileManagementControllerProvider,
    );
    final ChildProfileManagementController controller = ref.read(
      childProfileManagementControllerProvider.notifier,
    );
    final _ManagementVisualState visualState = resolveManagementVisualState(
      context,
      model,
    );
    final ChildProfileSnapshot? snapshot = model.snapshot;

    return ChildProfileManagementView(
      model: model,
      nicknameController: _nicknameController,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onNicknameChanged: controller.updateNickname,
      onAgeChanged: controller.updateAgeBand,
      onLanguageChanged: controller.updateLanguageMode,
      onArchive: () {
        controller.requestArchive();
        if (snapshot != null) {
          _syncNickname(snapshot);
        }
      },
      onPrimary: switch (visualState) {
        _ManagementVisualState.standard ||
        _ManagementVisualState.reducedMotion ||
        _ManagementVisualState.largeText =>
          model.canReview ? controller.reviewUpdate : null,
        _ManagementVisualState.updateConfirmation => () async {
          final ChildProfileSnapshot? result = await controller.submitUpdate();
          if (result != null && mounted) {
            _syncNickname(result);
          }
        },
        _ManagementVisualState.archiveConfirmation => () async {
          final ChildProfileSnapshot? result = await controller
              .confirmArchive();
          if (result != null && mounted) {
            _syncNickname(result);
          }
        },
        _ManagementVisualState.updateSuccess => controller.edit,
        _ManagementVisualState.archiveSuccess ||
        _ManagementVisualState.readOnly =>
          snapshot == null ? widget.onBack : () => widget.onCompleted(snapshot),
        _ManagementVisualState.minimumData =>
          model.canReview ? controller.reviewUpdate : null,
        _ManagementVisualState.recoverable ||
        _ManagementVisualState.offline => () async {
          final ChildProfileSnapshot? result = await controller.retry();
          if (result != null && mounted) {
            _syncNickname(result);
          }
        },
        _ManagementVisualState.blocking ||
        _ManagementVisualState.permissionDenied => widget.onBack,
        _ManagementVisualState.sessionExpired =>
          model.failureReason ==
                  ChildProfileManagementFailureReason
                      .recentAuthenticationRequired
              ? widget.onRecentAuthentication
              : widget.onSignIn,
        _ManagementVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        _ManagementVisualState.updateConfirmation => controller.continueEditing,
        _ManagementVisualState.archiveConfirmation => () {
          controller.edit();
          if (snapshot != null) {
            _syncNickname(snapshot);
          }
        },
        _ManagementVisualState.updateSuccess =>
          snapshot == null ? widget.onBack : () => widget.onCompleted(snapshot),
        _ManagementVisualState.blocking ||
        _ManagementVisualState.permissionDenied ||
        _ManagementVisualState.readOnly => widget.onHelp,
        _ => widget.onBack,
      },
    );
  }
}

final class ChildProfileManagementView extends StatelessWidget {
  const ChildProfileManagementView({
    required this.model,
    required this.nicknameController,
    required this.onBack,
    required this.onHelp,
    required this.onNicknameChanged,
    required this.onAgeChanged,
    required this.onLanguageChanged,
    required this.onArchive,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final ChildProfileManagementModel model;
  final TextEditingController nicknameController;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<ChildAgeBand?>? onAgeChanged;
  final ValueChanged<ChildLanguageMode?>? onLanguageChanged;
  final VoidCallback? onArchive;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _ManagementVisualState visualState = resolveManagementVisualState(
      context,
      model,
    );
    final _ManagementVisualCopy visualCopy = managementVisualCopy(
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
                  backSemanticLabel: copy.childProfileManagementBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.childProfileManagementHelpAction,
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
              child: ApStateView<ChildProfileSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<ChildProfileSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _ChildProfileManagementBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        nicknameController: nicknameController,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onNicknameChanged: onNicknameChanged,
                        onAgeChanged: onAgeChanged,
                        onLanguageChanged: onLanguageChanged,
                        onArchive: onArchive,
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

final class _ChildProfileManagementBody extends StatelessWidget {
  const _ChildProfileManagementBody({
    required this.model,
    required this.nicknameController,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onNicknameChanged,
    required this.onAgeChanged,
    required this.onLanguageChanged,
    required this.onArchive,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final ChildProfileManagementModel model;
  final TextEditingController nicknameController;
  final _ManagementVisualState visualState;
  final _ManagementVisualCopy visualCopy;
  final AppLocalizations copy;
  final ValueChanged<String>? onNicknameChanged;
  final ValueChanged<ChildAgeBand?>? onAgeChanged;
  final ValueChanged<ChildLanguageMode?>? onLanguageChanged;
  final VoidCallback? onArchive;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _showForm =>
      model.snapshot != null &&
      (visualState == _ManagementVisualState.standard ||
          visualState == _ManagementVisualState.reducedMotion ||
          visualState == _ManagementVisualState.largeText ||
          visualState == _ManagementVisualState.minimumData ||
          visualState == _ManagementVisualState.loading ||
          visualState == _ManagementVisualState.offline);

  bool get _showSummary =>
      model.snapshot != null &&
      (visualState == _ManagementVisualState.updateConfirmation ||
          visualState == _ManagementVisualState.archiveConfirmation ||
          visualState == _ManagementVisualState.updateSuccess ||
          visualState == _ManagementVisualState.archiveSuccess ||
          visualState == _ManagementVisualState.recoverable ||
          visualState == _ManagementVisualState.readOnly);

  bool get _showResult =>
      model.snapshot == null && visualState != _ManagementVisualState.loading;

  @override
  Widget build(BuildContext context) {
    final bool loading = visualState == _ManagementVisualState.loading;
    final bool archiveConfirmation =
        visualState == _ManagementVisualState.archiveConfirmation;
    final ChildProfileDraft draft = _visibleDraft(model);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ManagementHero(
          visualCopy: visualCopy,
          illustrationLabel: copy.childProfileManagementIllustrationLabel,
          archived:
              visualState == _ManagementVisualState.archiveSuccess ||
              visualState == _ManagementVisualState.readOnly,
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        if (_showForm)
          ChildProfileMinimalFieldsForm(
            draft: draft,
            nicknameController: nicknameController,
            locked: loading || visualState == _ManagementVisualState.offline,
            showValidation: visualState == _ManagementVisualState.minimumData,
            fieldIssues: model.fieldIssues,
            onNicknameChanged: onNicknameChanged,
            onAgeChanged: onAgeChanged,
            onLanguageChanged: onLanguageChanged,
          )
        else if (_showSummary)
          ChildProfileMinimalSummary(
            draft: draft,
            semanticLabel: copy.childProfileManagementSummaryLabel,
            footnote:
                visualState == _ManagementVisualState.archiveSuccess ||
                    visualState == _ManagementVisualState.archiveConfirmation ||
                    visualState == _ManagementVisualState.readOnly
                ? copy.childProfileManagementArchiveFootnote
                : copy.childProfileManagementSafeFootnote,
          )
        else if (_showResult)
          _ManagementResult(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
          )
        else
          const _ManagementLoadingSurface(),
        const SizedBox(height: ApSpacing.cardSmall),
        if (!_showResult)
          _ManagementNotice(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
            loading: loading,
            announce:
                loading ||
                visualState == _ManagementVisualState.updateSuccess ||
                visualState == _ManagementVisualState.archiveSuccess ||
                visualState == _ManagementVisualState.recoverable ||
                visualState == _ManagementVisualState.blocking,
          ),
        const SizedBox(height: ApSpacing.cardSmall),
        if (archiveConfirmation)
          ApDestructiveButton(
            key: const ValueKey<String>('child-profile-confirm-archive'),
            label: visualCopy.primaryAction,
            onPressed: onPrimary,
            loading: loading,
            loadingSemanticLabel: copy.childProfileManagementArchivingAction,
          )
        else
          ApPrimaryButton(
            key: const ValueKey<String>('child-profile-management-primary'),
            label: visualCopy.primaryAction,
            onPressed: onPrimary,
            loading: loading,
            loadingSemanticLabel:
                model.operation == ChildProfileManagementOperation.archive
                ? copy.childProfileManagementArchivingAction
                : copy.childProfileManagementSavingAction,
          ),
        if (visualCopy.secondaryAction.isNotEmpty) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApSecondaryButton(
            label: visualCopy.secondaryAction,
            onPressed: loading ? null : onSecondary,
          ),
        ],
        if ((visualState == _ManagementVisualState.standard ||
                visualState == _ManagementVisualState.reducedMotion ||
                visualState == _ManagementVisualState.largeText) &&
            model.snapshot?.isArchived == false) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApDestructiveButton(
            key: const ValueKey<String>('child-profile-archive'),
            label: copy.childProfileManagementArchiveAction,
            onPressed: loading ? null : onArchive,
          ),
        ],
        const SizedBox(height: ApSpacing.cardSmall / 2),
        Text(
          visualCopy.footnote,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _ManagementHero extends StatelessWidget {
  const _ManagementHero({
    required this.visualCopy,
    required this.illustrationLabel,
    required this.archived,
  });

  final _ManagementVisualCopy visualCopy;
  final String illustrationLabel;
  final bool archived;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool stack =
          constraints.maxWidth < 320 ||
          MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget signal = _ManagementSignal(
        semanticLabel: illustrationLabel,
        tone: visualCopy.tone,
        archived: archived,
      );
      final Widget heading = _ManagementHeading(visualCopy: visualCopy);
      return stack
          ? Column(
              children: <Widget>[
                signal,
                const SizedBox(height: ApSpacing.cardSmall),
                heading,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                signal,
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(child: heading),
              ],
            );
    },
  );
}

final class _ManagementHeading extends StatelessWidget {
  const _ManagementHeading({required this.visualCopy});

  final _ManagementVisualCopy visualCopy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        visualCopy.overline,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: _toneColor(visualCopy.tone),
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
            fontSize: 27,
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

final class _ManagementSignal extends StatelessWidget {
  const _ManagementSignal({
    required this.semanticLabel,
    required this.tone,
    required this.archived,
  });

  final String semanticLabel;
  final _ManagementTone tone;
  final bool archived;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: Center(
        child: Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _toneColor(tone).withValues(alpha: 0.08),
            border: Border.all(color: _toneColor(tone).withValues(alpha: 0.28)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Icon(
                archived
                    ? Icons.inventory_2_outlined
                    : Icons.manage_accounts_rounded,
                size: 52,
                color: _toneColor(tone),
              ),
              Positioned(
                right: 4,
                bottom: 4,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ApColorTokens.surface,
                    border: Border.all(color: ApColorTokens.border),
                  ),
                  child: Icon(
                    archived ? Icons.lock_outline_rounded : Icons.edit_rounded,
                    size: 17,
                    color: ApColorTokens.navy,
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

final class _ManagementLoadingSurface extends StatelessWidget {
  const _ManagementLoadingSurface();

  @override
  Widget build(BuildContext context) => ApTrustIdentityFormSurface(
    child: Column(
      children: <Widget>[
        const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        Container(
          height: 12,
          width: 180,
          decoration: BoxDecoration(
            color: ApColorTokens.border,
            borderRadius: BorderRadius.circular(ApRadius.input),
          ),
        ),
      ],
    ),
  );
}

final class _ManagementNotice extends StatelessWidget {
  const _ManagementNotice({
    required this.title,
    required this.message,
    required this.tone,
    required this.loading,
    required this.announce,
  });

  final String title;
  final String message;
  final _ManagementTone tone;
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

final class _ManagementResult extends StatelessWidget {
  const _ManagementResult({
    required this.title,
    required this.message,
    required this.tone,
  });

  final String title;
  final String message;
  final _ManagementTone tone;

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

enum _ManagementVisualState {
  standard,
  loading,
  updateSuccess,
  archiveSuccess,
  minimumData,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  readOnly,
  updateConfirmation,
  archiveConfirmation,
  reducedMotion,
  largeText,
}

enum _ManagementTone { neutral, success, warning, error }

final class _ManagementVisualCopy {
  const _ManagementVisualCopy({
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
  final _ManagementTone tone;
}

_ManagementVisualState resolveManagementVisualState(
  BuildContext context,
  ChildProfileManagementModel model,
) {
  if (model.screenState is ApScreenLoading<ChildProfileSnapshot>) {
    return _ManagementVisualState.loading;
  }
  if (model.step == ChildProfileManagementStep.archiveSuccess) {
    return _ManagementVisualState.archiveSuccess;
  }
  if (model.step == ChildProfileManagementStep.updateSuccess) {
    return _ManagementVisualState.updateSuccess;
  }
  if (model.step == ChildProfileManagementStep.archiveConfirmation &&
      model.screenState is ApScreenContent<ChildProfileSnapshot>) {
    return _ManagementVisualState.archiveConfirmation;
  }
  if (model.step == ChildProfileManagementStep.updateConfirmation &&
      model.screenState is ApScreenContent<ChildProfileSnapshot>) {
    return _ManagementVisualState.updateConfirmation;
  }
  return switch (model.screenState) {
    ApScreenContent<ChildProfileSnapshot>() =>
      model.snapshot?.isArchived == true
          ? _ManagementVisualState.readOnly
          : MediaQuery.textScalerOf(context).scale(1) >= 1.7
          ? _ManagementVisualState.largeText
          : MediaQuery.disableAnimationsOf(context)
          ? _ManagementVisualState.reducedMotion
          : _ManagementVisualState.standard,
    ApScreenRecoverableError<ChildProfileSnapshot>() =>
      model.failureReason == ChildProfileManagementFailureReason.minimumData
          ? _ManagementVisualState.minimumData
          : _ManagementVisualState.recoverable,
    ApScreenBlockingError<ChildProfileSnapshot>() =>
      _ManagementVisualState.blocking,
    ApScreenOfflineWithCache<ChildProfileSnapshot>() ||
    ApScreenOfflineWithoutCache<ChildProfileSnapshot>() =>
      _ManagementVisualState.offline,
    ApScreenPermissionDenied<ChildProfileSnapshot>() =>
      _ManagementVisualState.permissionDenied,
    ApScreenSessionExpired<ChildProfileSnapshot>() =>
      _ManagementVisualState.sessionExpired,
    ApScreenReadOnly<ChildProfileSnapshot>() => _ManagementVisualState.readOnly,
    ApScreenInitial<ChildProfileSnapshot>() ||
    ApScreenEmpty<ChildProfileSnapshot>() ||
    ApScreenPermissionRequired<ChildProfileSnapshot>() =>
      _ManagementVisualState.blocking,
    ApScreenLoading<ChildProfileSnapshot>() => _ManagementVisualState.loading,
  };
}

_ManagementVisualCopy managementVisualCopy(
  AppLocalizations copy,
  _ManagementVisualState state,
  ChildProfileManagementModel model,
) => switch (state) {
  _ManagementVisualState.standard => _ManagementVisualCopy(
    overline: copy.childProfileManagementDefaultOverline,
    title: copy.childProfileManagementDefaultTitle,
    message: copy.childProfileManagementDefaultMessage,
    noticeTitle: copy.childProfileManagementDefaultNoticeTitle,
    noticeMessage: copy.childProfileManagementDefaultNoticeMessage,
    primaryAction: copy.childProfileManagementReviewAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.reducedMotion => _ManagementVisualCopy(
    overline: copy.childProfileManagementDefaultOverline,
    title: copy.childProfileManagementDefaultTitle,
    message: copy.childProfileManagementDefaultMessage,
    noticeTitle: copy.childProfileManagementReducedMotionNoticeTitle,
    noticeMessage: copy.childProfileManagementReducedMotionNoticeMessage,
    primaryAction: copy.childProfileManagementReviewAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.largeText => _ManagementVisualCopy(
    overline: copy.childProfileManagementDefaultOverline,
    title: copy.childProfileManagementDefaultTitle,
    message: copy.childProfileManagementDefaultMessage,
    noticeTitle: copy.childProfileManagementLargeTextNoticeTitle,
    noticeMessage: copy.childProfileManagementLargeTextNoticeMessage,
    primaryAction: copy.childProfileManagementReviewAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.loading => _ManagementVisualCopy(
    overline: copy.childProfileManagementLoadingOverline,
    title: copy.childProfileManagementLoadingTitle,
    message: copy.childProfileManagementLoadingMessage,
    noticeTitle: copy.childProfileManagementLoadingNoticeTitle,
    noticeMessage: copy.childProfileManagementLoadingNoticeMessage,
    primaryAction: model.operation == ChildProfileManagementOperation.archive
        ? copy.childProfileManagementArchivingAction
        : copy.childProfileManagementSavingAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.updateConfirmation => _ManagementVisualCopy(
    overline: copy.childProfileManagementUpdateConfirmationOverline,
    title: copy.childProfileManagementUpdateConfirmationTitle,
    message: copy.childProfileManagementUpdateConfirmationMessage,
    noticeTitle: copy.childProfileManagementUpdateConfirmationNoticeTitle,
    noticeMessage: copy.childProfileManagementUpdateConfirmationNoticeMessage,
    primaryAction: copy.childProfileManagementSaveAction,
    secondaryAction: copy.childProfileManagementEditAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.updateSuccess => _ManagementVisualCopy(
    overline: copy.childProfileManagementUpdateSuccessOverline,
    title: copy.childProfileManagementUpdateSuccessTitle,
    message: copy.childProfileManagementUpdateSuccessMessage,
    noticeTitle: copy.childProfileManagementUpdateSuccessNoticeTitle,
    noticeMessage: copy.childProfileManagementUpdateSuccessNoticeMessage,
    primaryAction: copy.childProfileManagementManageMoreAction,
    secondaryAction: copy.childProfileManagementDoneAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.success,
  ),
  _ManagementVisualState.archiveConfirmation => _ManagementVisualCopy(
    overline: copy.childProfileManagementArchiveConfirmationOverline,
    title: copy.childProfileManagementArchiveConfirmationTitle,
    message: copy.childProfileManagementArchiveConfirmationMessage,
    noticeTitle: copy.childProfileManagementArchiveConfirmationNoticeTitle,
    noticeMessage: copy.childProfileManagementArchiveConfirmationNoticeMessage,
    primaryAction: copy.childProfileManagementConfirmArchiveAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementArchiveFootnote,
    tone: _ManagementTone.error,
  ),
  _ManagementVisualState.archiveSuccess => _ManagementVisualCopy(
    overline: copy.childProfileManagementArchiveSuccessOverline,
    title: copy.childProfileManagementArchiveSuccessTitle,
    message: copy.childProfileManagementArchiveSuccessMessage,
    noticeTitle: copy.childProfileManagementArchiveSuccessNoticeTitle,
    noticeMessage: copy.childProfileManagementArchiveSuccessNoticeMessage,
    primaryAction: copy.childProfileManagementDoneAction,
    secondaryAction: '',
    footnote: copy.childProfileManagementArchiveFootnote,
    tone: _ManagementTone.success,
  ),
  _ManagementVisualState.minimumData => _ManagementVisualCopy(
    overline: copy.childProfileManagementRecoverableOverline,
    title: copy.childProfileManagementMinimumTitle,
    message: copy.childProfileManagementMinimumMessage,
    noticeTitle: copy.childProfileManagementDefaultNoticeTitle,
    noticeMessage: copy.childProfileManagementDefaultNoticeMessage,
    primaryAction: copy.childProfileManagementReviewAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.warning,
  ),
  _ManagementVisualState.recoverable => _ManagementVisualCopy(
    overline: copy.childProfileManagementRecoverableOverline,
    title:
        model.failureReason == ChildProfileManagementFailureReason.staleVersion
        ? copy.childProfileManagementStaleTitle
        : copy.childProfileManagementRecoverableTitle,
    message:
        model.failureReason == ChildProfileManagementFailureReason.staleVersion
        ? copy.childProfileManagementStaleMessage
        : copy.childProfileManagementRecoverableMessage,
    noticeTitle: copy.childProfileManagementRecoverableNoticeTitle,
    noticeMessage: copy.childProfileManagementRecoverableNoticeMessage,
    primaryAction:
        model.failureReason == ChildProfileManagementFailureReason.staleVersion
        ? copy.childProfileManagementReloadAction
        : copy.childProfileManagementRetryAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.warning,
  ),
  _ManagementVisualState.blocking => _ManagementVisualCopy(
    overline: copy.childProfileManagementBlockingOverline,
    title: copy.childProfileManagementBlockingTitle,
    message: copy.childProfileManagementBlockingMessage,
    noticeTitle: copy.childProfileManagementBlockingNoticeTitle,
    noticeMessage: copy.childProfileManagementBlockingNoticeMessage,
    primaryAction: copy.childProfileManagementDoneAction,
    secondaryAction: copy.childProfileManagementHelpAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.error,
  ),
  _ManagementVisualState.offline => _ManagementVisualCopy(
    overline: copy.childProfileManagementOfflineOverline,
    title: copy.childProfileManagementOfflineTitle,
    message: copy.childProfileManagementOfflineMessage,
    noticeTitle: copy.childProfileManagementOfflineNoticeTitle,
    noticeMessage: copy.childProfileManagementOfflineNoticeMessage,
    primaryAction: copy.childProfileManagementReconnectAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.warning,
  ),
  _ManagementVisualState.permissionDenied => _ManagementVisualCopy(
    overline: copy.childProfileManagementDeniedOverline,
    title: copy.childProfileManagementDeniedTitle,
    message: copy.childProfileManagementDeniedMessage,
    noticeTitle: copy.childProfileManagementDeniedNoticeTitle,
    noticeMessage: copy.childProfileManagementDeniedNoticeMessage,
    primaryAction: copy.childProfileManagementDoneAction,
    secondaryAction: copy.childProfileManagementHelpAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.error,
  ),
  _ManagementVisualState.sessionExpired => _ManagementVisualCopy(
    overline: copy.childProfileManagementExpiredOverline,
    title:
        model.failureReason ==
            ChildProfileManagementFailureReason.recentAuthenticationRequired
        ? copy.childProfileManagementRecentAuthTitle
        : copy.childProfileManagementExpiredTitle,
    message:
        model.failureReason ==
            ChildProfileManagementFailureReason.recentAuthenticationRequired
        ? copy.childProfileManagementRecentAuthMessage
        : copy.childProfileManagementExpiredMessage,
    noticeTitle: copy.childProfileManagementExpiredNoticeTitle,
    noticeMessage: copy.childProfileManagementExpiredNoticeMessage,
    primaryAction:
        model.failureReason ==
            ChildProfileManagementFailureReason.recentAuthenticationRequired
        ? copy.childProfileManagementVerifyAction
        : copy.childProfileManagementSignInAction,
    secondaryAction: copy.childProfileManagementBackAction,
    footnote: copy.childProfileManagementSafeFootnote,
    tone: _ManagementTone.neutral,
  ),
  _ManagementVisualState.readOnly => _ManagementVisualCopy(
    overline: copy.childProfileManagementReadOnlyOverline,
    title: copy.childProfileManagementReadOnlyTitle,
    message: copy.childProfileManagementReadOnlyMessage,
    noticeTitle: copy.childProfileManagementReadOnlyNoticeTitle,
    noticeMessage: copy.childProfileManagementReadOnlyNoticeMessage,
    primaryAction: copy.childProfileManagementDoneAction,
    secondaryAction: copy.childProfileManagementHelpAction,
    footnote: copy.childProfileManagementArchiveFootnote,
    tone: _ManagementTone.neutral,
  ),
};

ChildProfileDraft _visibleDraft(ChildProfileManagementModel model) =>
    model.draft;

Color _toneColor(_ManagementTone tone) => switch (tone) {
  _ManagementTone.neutral => ApColorTokens.navy,
  _ManagementTone.success => ApColorTokens.teal,
  _ManagementTone.warning => ApColorTokens.orange,
  _ManagementTone.error => ApColorTokens.coral,
};

IconData _toneIcon(_ManagementTone tone) => switch (tone) {
  _ManagementTone.neutral => Icons.info_outline_rounded,
  _ManagementTone.success => Icons.check_rounded,
  _ManagementTone.warning => Icons.priority_high_rounded,
  _ManagementTone.error => Icons.lock_outline_rounded,
};
