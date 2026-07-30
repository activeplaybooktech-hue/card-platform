import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/family_member_detail/application/family_member_detail_controller.dart';
import 'package:family_mobile/features/household/family_member_detail/domain/family_member_detail.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class FamilyMemberDetailScreen extends ConsumerStatefulWidget {
  const FamilyMemberDetailScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onChildScope,
    required this.onCompleted,
    super.key,
  });

  final FamilyMemberDetailContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final VoidCallback onRecentAuthentication;
  final ValueChanged<FamilyMemberDetailSnapshot> onChildScope;
  final VoidCallback onCompleted;

  @override
  ConsumerState<FamilyMemberDetailScreen> createState() =>
      _FamilyMemberDetailScreenState();
}

final class _FamilyMemberDetailScreenState
    extends ConsumerState<FamilyMemberDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_begin()));
  }

  @override
  void didUpdateWidget(FamilyMemberDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      unawaited(_begin());
    }
  }

  Future<void> _begin() async {
    if (!mounted) {
      return;
    }
    final FamilyMemberDetailController controller = ref.read(
      familyMemberDetailControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final FamilyMemberDetailModel model = ref.watch(
      familyMemberDetailControllerProvider,
    );
    final FamilyMemberDetailController controller = ref.read(
      familyMemberDetailControllerProvider.notifier,
    );
    final FamilyMemberDetailVisualState visualState =
        resolveFamilyMemberDetailState(context, model);
    return FamilyMemberDetailView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onRoleChanged: controller.selectRole,
      onChildScope: model.snapshot == null
          ? null
          : () => widget.onChildScope(model.snapshot!),
      onRevoke: controller.reviewRevoke,
      onPrimary: switch (visualState) {
        FamilyMemberDetailVisualState.standard ||
        FamilyMemberDetailVisualState.reducedMotion ||
        FamilyMemberDetailVisualState.largeText =>
          model.hasRoleChange ? controller.reviewUpdate : null,
        FamilyMemberDetailVisualState.confirmation => () async {
          await controller.submitUpdate();
        },
        FamilyMemberDetailVisualState.destructiveConfirmation => () async {
          await controller.confirmRevoke();
        },
        FamilyMemberDetailVisualState.success => widget.onCompleted,
        FamilyMemberDetailVisualState.recoverable ||
        FamilyMemberDetailVisualState.offline => () => unawaited(
          controller.retry(),
        ),
        FamilyMemberDetailVisualState.permissionRequired =>
          widget.onRecentAuthentication,
        FamilyMemberDetailVisualState.sessionExpired => widget.onSignIn,
        FamilyMemberDetailVisualState.permissionDenied ||
        FamilyMemberDetailVisualState.readOnly ||
        FamilyMemberDetailVisualState.blocking => widget.onBack,
        FamilyMemberDetailVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        FamilyMemberDetailVisualState.confirmation ||
        FamilyMemberDetailVisualState.destructiveConfirmation =>
          controller.edit,
        FamilyMemberDetailVisualState.blocking ||
        FamilyMemberDetailVisualState.permissionDenied ||
        FamilyMemberDetailVisualState.readOnly => widget.onHelp,
        _ => widget.onBack,
      },
    );
  }
}

enum FamilyMemberDetailVisualState {
  standard,
  loading,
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

FamilyMemberDetailVisualState resolveFamilyMemberDetailState(
  BuildContext context,
  FamilyMemberDetailModel model,
) {
  if (model.step == FamilyMemberDetailStep.success) {
    return FamilyMemberDetailVisualState.success;
  }
  if (model.step == FamilyMemberDetailStep.confirmation) {
    return FamilyMemberDetailVisualState.confirmation;
  }
  if (model.step == FamilyMemberDetailStep.destructiveConfirmation) {
    return FamilyMemberDetailVisualState.destructiveConfirmation;
  }
  return switch (model.screenState) {
    ApScreenLoading<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.loading,
    ApScreenRecoverableError<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.recoverable,
    ApScreenBlockingError<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.blocking,
    ApScreenOfflineWithCache<FamilyMemberDetailSnapshot>() ||
    ApScreenOfflineWithoutCache<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.offline,
    ApScreenPermissionDenied<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.permissionDenied,
    ApScreenSessionExpired<FamilyMemberDetailSnapshot>()
        when model.failureReason ==
            FamilyMemberDetailFailureReason.recentAuthenticationRequired =>
      FamilyMemberDetailVisualState.permissionRequired,
    ApScreenSessionExpired<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.sessionExpired,
    ApScreenReadOnly<FamilyMemberDetailSnapshot>() =>
      FamilyMemberDetailVisualState.readOnly,
    _ when MediaQuery.textScalerOf(context).scale(1) >= 1.7 =>
      FamilyMemberDetailVisualState.largeText,
    _ when MediaQuery.disableAnimationsOf(context) =>
      FamilyMemberDetailVisualState.reducedMotion,
    _ => FamilyMemberDetailVisualState.standard,
  };
}

final class FamilyMemberDetailView extends StatelessWidget {
  const FamilyMemberDetailView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onRoleChanged,
    required this.onChildScope,
    required this.onRevoke,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final FamilyMemberDetailModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final ValueChanged<FamilyMemberRole>? onRoleChanged;
  final VoidCallback? onChildScope;
  final VoidCallback? onRevoke;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final FamilyMemberDetailVisualState visualState =
        resolveFamilyMemberDetailState(context, model);
    final _MemberVisualCopy visualCopy = _copyFor(copy, visualState, model);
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
                  backSemanticLabel: copy.familyMemberDetailBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.familyMemberDetailHelpAction,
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
              child: ApStateView<FamilyMemberDetailSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<FamilyMemberDetailSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _MemberDetailBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onRoleChanged: onRoleChanged,
                        onChildScope: onChildScope,
                        onRevoke: onRevoke,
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

final class _MemberDetailBody extends StatelessWidget {
  const _MemberDetailBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onRoleChanged,
    required this.onChildScope,
    required this.onRevoke,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final FamilyMemberDetailModel model;
  final FamilyMemberDetailVisualState visualState;
  final _MemberVisualCopy visualCopy;
  final AppLocalizations copy;
  final ValueChanged<FamilyMemberRole>? onRoleChanged;
  final VoidCallback? onChildScope;
  final VoidCallback? onRevoke;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _showEditor =>
      model.snapshot != null &&
      (visualState == FamilyMemberDetailVisualState.standard ||
          visualState == FamilyMemberDetailVisualState.reducedMotion ||
          visualState == FamilyMemberDetailVisualState.largeText ||
          visualState == FamilyMemberDetailVisualState.offline ||
          visualState == FamilyMemberDetailVisualState.readOnly);

  @override
  Widget build(BuildContext context) {
    final bool loading = visualState == FamilyMemberDetailVisualState.loading;
    final bool destructive =
        visualState == FamilyMemberDetailVisualState.destructiveConfirmation;
    final double gap = MediaQuery.sizeOf(context).height < 900
        ? ApSpacing.cardSmall / 2
        : ApSpacing.cardSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MemberHero(
          visualCopy: visualCopy,
          snapshot: model.snapshot,
          copy: copy,
        ),
        SizedBox(height: gap),
        if (loading)
          const _MemberLoadingSurface()
        else if (_showEditor)
          _MemberEditor(
            snapshot: model.snapshot!,
            selectedRole: model.selectedRole ?? model.snapshot!.role,
            readOnly:
                visualState == FamilyMemberDetailVisualState.offline ||
                visualState == FamilyMemberDetailVisualState.readOnly,
            copy: copy,
            onRoleChanged: onRoleChanged,
            onChildScope: onChildScope,
          )
        else if (visualState == FamilyMemberDetailVisualState.confirmation)
          _MemberComparison(
            before: model.snapshot!.role,
            after: model.selectedRole!,
            copy: copy,
          )
        else if (destructive)
          _MemberRevokeImpact(copy: copy)
        else
          _MemberStatusPanel(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
            prominent: true,
          ),
        if (_showEditor || loading) ...<Widget>[
          SizedBox(height: gap),
          _MemberStatusPanel(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
            loading: loading,
          ),
        ],
        SizedBox(height: gap),
        if (destructive)
          ApDestructiveButton(
            key: const ValueKey<String>('member-detail-confirm-revoke'),
            label: visualCopy.primaryAction,
            onPressed: onPrimary,
            loading: loading,
            loadingSemanticLabel: copy.familyMemberDetailWorkingLabel,
          )
        else
          ApPrimaryButton(
            key: const ValueKey<String>('member-detail-primary'),
            label: visualCopy.primaryAction,
            onPressed: onPrimary,
            loading: loading,
            loadingSemanticLabel: copy.familyMemberDetailWorkingLabel,
          ),
        if (visualCopy.secondaryAction.isNotEmpty) ...<Widget>[
          SizedBox(height: gap / 2),
          ApTertiaryButton(
            label: visualCopy.secondaryAction,
            onPressed: loading ? null : onSecondary,
          ),
        ],
        if (_showEditor &&
            model.snapshot?.canManage == true &&
            visualState != FamilyMemberDetailVisualState.offline &&
            visualState != FamilyMemberDetailVisualState.readOnly) ...<Widget>[
          SizedBox(height: gap / 2),
          ApDestructiveButton(
            key: const ValueKey<String>('member-detail-revoke'),
            label: copy.familyMemberDetailRevokeAction,
            onPressed: loading ? null : onRevoke,
          ),
        ],
        SizedBox(height: gap / 2),
        Text(
          copy.familyMemberDetailFootnote,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _MemberHero extends StatelessWidget {
  const _MemberHero({
    required this.visualCopy,
    required this.snapshot,
    required this.copy,
  });

  final _MemberVisualCopy visualCopy;
  final FamilyMemberDetailSnapshot? snapshot;
  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) {
    final int childCount = snapshot?.childProfileIds.length ?? 0;
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
    final bool compactHeight = MediaQuery.sizeOf(context).height < 900;
    return Column(
      children: <Widget>[
        Semantics(
          image: true,
          label: visualCopy.title,
          child: ExcludeSemantics(
            child: SizedBox(
              height: compactHeight ? 100 : 122,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: compactHeight ? 230 : 252,
                    height: compactHeight ? 74 : 88,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: ApColorTokens.teal.withValues(alpha: 0.34),
                      ),
                    ),
                  ),
                  if (!largeText) ...<Widget>[
                    Positioned(
                      left: 44,
                      child: _OrbitCount(
                        count: '$childCount',
                        label: copy.familyMemberDetailScopeTitle,
                      ),
                    ),
                    Positioned(
                      right: 44,
                      child: _OrbitCount(
                        count: '2',
                        label: copy.familyMemberDetailChooseRoleLabel,
                      ),
                    ),
                  ],
                  Container(
                    width: compactHeight ? 68 : 80,
                    height: compactHeight ? 76 : 88,
                    decoration: BoxDecoration(
                      color: ApColorTokens.navy,
                      borderRadius: BorderRadius.circular(ApRadius.card),
                      border: Border.all(color: ApColorTokens.blue, width: 4),
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: compactHeight ? 42 : 48,
                    ),
                  ),
                  Positioned(
                    right: 102,
                    bottom: 5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _toneColor(visualCopy.tone),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ApColorTokens.surface,
                          width: 3,
                        ),
                      ),
                      child: const SizedBox.square(
                        dimension: 32,
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Text(
          visualCopy.overline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: _toneColor(visualCopy.tone),
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        SizedBox(
          height: compactHeight
              ? ApSpacing.cardSmall / 4
              : ApSpacing.cardSmall / 2,
        ),
        Semantics(
          header: true,
          child: Text(
            visualCopy.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: ApColorTokens.navy,
              fontSize: compactHeight ? 25 : 27,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(
          height: compactHeight
              ? ApSpacing.cardSmall / 4
              : ApSpacing.cardSmall / 2,
        ),
        Text(
          visualCopy.message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }
}

final class _OrbitCount extends StatelessWidget {
  const _OrbitCount({required this.count, required this.label});

  final String count;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    width: 66,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    decoration: BoxDecoration(
      color: ApColorTokens.surface,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: ApColorTokens.border),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          count,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: ApColorTokens.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.fade,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ApColorTokens.softInk,
            fontSize: 10,
            height: 1.2,
          ),
        ),
      ],
    ),
  );
}

final class _MemberEditor extends StatelessWidget {
  const _MemberEditor({
    required this.snapshot,
    required this.selectedRole,
    required this.readOnly,
    required this.copy,
    required this.onRoleChanged,
    required this.onChildScope,
  });

  final FamilyMemberDetailSnapshot snapshot;
  final FamilyMemberRole selectedRole;
  final bool readOnly;
  final AppLocalizations copy;
  final ValueChanged<FamilyMemberRole>? onRoleChanged;
  final VoidCallback? onChildScope;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).height < 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MemberSummary(snapshot: snapshot, copy: copy),
        SizedBox(
          height: compact ? ApSpacing.cardSmall / 2 : ApSpacing.cardSmall,
        ),
        _MemberSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                copy.familyMemberDetailCurrentRoleLabel,
                style:
                    (compact
                            ? Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                height: 1.2,
                              )
                            : Theme.of(context).textTheme.bodySmall)
                        ?.copyWith(color: ApColorTokens.softInk),
              ),
              Text(
                copy.familyMemberDetailChooseRoleLabel,
                style: compact
                    ? Theme.of(context).textTheme.labelMedium
                    : Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(
                height: compact ? ApSpacing.cardSmall / 2 : ApSpacing.cardSmall,
              ),
              _RoleOption(
                role: FamilyMemberRole.caregiver,
                selected: selectedRole == FamilyMemberRole.caregiver,
                title: copy.familyMemberDetailCaregiverRole,
                message: copy.familyMemberDetailCaregiverDescription,
                enabled: !readOnly && snapshot.canManage,
                onChanged: onRoleChanged,
              ),
              const SizedBox(height: ApSpacing.cardSmall / 2),
              _RoleOption(
                role: FamilyMemberRole.familyAdmin,
                selected: selectedRole == FamilyMemberRole.familyAdmin,
                title: copy.familyMemberDetailAdminRole,
                message: copy.familyMemberDetailAdminDescription,
                enabled: !readOnly && snapshot.canManage,
                onChanged: onRoleChanged,
              ),
              Divider(
                height: compact ? ApSpacing.cardSmall : ApSpacing.cardLarge,
              ),
              Semantics(
                button: !readOnly,
                label:
                    '${copy.familyMemberDetailScopeTitle}. '
                    '${copy.familyMemberDetailScopeCount(snapshot.childProfileIds.length)}',
                child: ExcludeSemantics(
                  child: InkWell(
                    onTap: readOnly ? null : onChildScope,
                    borderRadius: BorderRadius.circular(ApRadius.input),
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final Widget summary = Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.child_care_outlined,
                                  color: ApColorTokens.blue,
                                ),
                                const SizedBox(width: ApSpacing.cardSmall),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        copy.familyMemberDetailScopeTitle,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelLarge,
                                      ),
                                      Text(
                                        copy.familyMemberDetailScopeCount(
                                          snapshot.childProfileIds.length,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: ApColorTokens.softInk,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                            final Widget? action = readOnly
                                ? null
                                : Text(
                                    copy.familyMemberDetailAdjustScopeAction,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: ApColorTokens.navy),
                                  );
                            final bool stack =
                                constraints.maxWidth < 340 ||
                                MediaQuery.textScalerOf(context).scale(1) >=
                                    1.7;
                            return ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 52),
                              child: stack
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        summary,
                                        if (action != null) ...<Widget>[
                                          const SizedBox(
                                            height: ApSpacing.cardSmall / 2,
                                          ),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: action,
                                          ),
                                        ],
                                      ],
                                    )
                                  : Row(
                                      children: <Widget>[
                                        Expanded(child: summary),
                                        if (action != null) action,
                                      ],
                                    ),
                            );
                          },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _MemberSummary extends StatelessWidget {
  const _MemberSummary({required this.snapshot, required this.copy});

  final FamilyMemberDetailSnapshot snapshot;
  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) {
    final String name =
        snapshot.displayName ?? copy.familyMemberDetailGenericName;
    return _MemberSurface(
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ApColorTokens.canvas,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _initials(name),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ApColorTokens.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: ApSpacing.cardSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: Theme.of(context).textTheme.labelLarge),
                Text(
                  '${_roleLabel(copy, snapshot.role)} · '
                  '${copy.familyMemberDetailActiveStatus}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.role,
    required this.selected,
    required this.title,
    required this.message,
    required this.enabled,
    required this.onChanged,
  });

  final FamilyMemberRole role;
  final bool selected;
  final String title;
  final String message;
  final bool enabled;
  final ValueChanged<FamilyMemberRole>? onChanged;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).height < 900;
    return Semantics(
      selected: selected,
      button: enabled,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey<String>('member-role-${role.name}'),
          onTap: enabled ? () => onChanged?.call(role) : null,
          borderRadius: BorderRadius.circular(ApRadius.input),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : ApMotionTokens.micro,
            constraints: BoxConstraints(minHeight: compact ? 48 : 62),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : ApSpacing.cardSmall,
              vertical: compact ? 6 : ApSpacing.cardSmall,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? ApColorTokens.teal.withValues(alpha: 0.06)
                  : ApColorTokens.surface,
              borderRadius: BorderRadius.circular(ApRadius.input),
              border: Border.all(
                color: selected ? ApColorTokens.teal : ApColorTokens.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? ApColorTokens.teal : ApColorTokens.softInk,
                ),
                SizedBox(
                  width: compact
                      ? ApSpacing.cardSmall / 2
                      : ApSpacing.cardSmall,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: compact
                            ? Theme.of(context).textTheme.labelMedium
                            : Theme.of(context).textTheme.labelLarge,
                      ),
                      Text(
                        message,
                        style:
                            (compact
                                    ? Theme.of(context).textTheme.bodySmall
                                          ?.copyWith(fontSize: 11, height: 1.2)
                                    : Theme.of(context).textTheme.bodySmall)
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
    );
  }
}

final class _MemberComparison extends StatelessWidget {
  const _MemberComparison({
    required this.before,
    required this.after,
    required this.copy,
  });

  final FamilyMemberRole before;
  final FamilyMemberRole after;
  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) => _MemberSurface(
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stack =
            constraints.maxWidth < 340 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.7;
        final Widget beforeCard = _ComparisonValue(
          label: copy.familyMemberDetailBeforeLabel,
          value: _roleLabel(copy, before),
        );
        final Widget afterCard = _ComparisonValue(
          label: copy.familyMemberDetailAfterLabel,
          value: _roleLabel(copy, after),
          highlighted: true,
        );
        return stack
            ? Column(
                children: <Widget>[
                  beforeCard,
                  const Padding(
                    padding: EdgeInsets.all(ApSpacing.cardSmall / 2),
                    child: Icon(Icons.arrow_downward_rounded),
                  ),
                  afterCard,
                ],
              )
            : Row(
                children: <Widget>[
                  Expanded(child: beforeCard),
                  const Padding(
                    padding: EdgeInsets.all(ApSpacing.cardSmall / 2),
                    child: Icon(Icons.arrow_forward_rounded),
                  ),
                  Expanded(child: afterCard),
                ],
              );
      },
    ),
  );
}

final class _ComparisonValue extends StatelessWidget {
  const _ComparisonValue({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 96),
    padding: const EdgeInsets.all(ApSpacing.cardSmall),
    decoration: BoxDecoration(
      color: highlighted
          ? ApColorTokens.teal.withValues(alpha: 0.07)
          : ApColorTokens.canvas,
      borderRadius: BorderRadius.circular(ApRadius.input),
      border: Border.all(
        color: highlighted ? ApColorTokens.teal : ApColorTokens.border,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.labelLarge),
      ],
    ),
  );
}

final class _MemberRevokeImpact extends StatelessWidget {
  const _MemberRevokeImpact({required this.copy});

  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) => _MemberSurface(
    child: Column(
      children: <Widget>[
        _ImpactRow(
          icon: Icons.close_rounded,
          color: ApColorTokens.coral,
          title: copy.familyMemberDetailRevokeImpactTitle,
          message: copy.familyMemberDetailRevokeImpactMessage,
        ),
        const Divider(height: ApSpacing.cardLarge),
        _ImpactRow(
          icon: Icons.check_rounded,
          color: ApColorTokens.teal,
          title: copy.familyMemberDetailPreservedTitle,
          message: copy.familyMemberDetailPreservedMessage,
        ),
      ],
    ),
  );
}

final class _ImpactRow extends StatelessWidget {
  const _ImpactRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.09),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      const SizedBox(width: ApSpacing.cardSmall),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
          ],
        ),
      ),
    ],
  );
}

final class _MemberLoadingSurface extends StatelessWidget {
  const _MemberLoadingSurface();

  @override
  Widget build(BuildContext context) => const _MemberSurface(
    child: SizedBox(
      height: 180,
      child: Center(
        child: SizedBox.square(
          dimension: 34,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    ),
  );
}

final class _MemberStatusPanel extends StatelessWidget {
  const _MemberStatusPanel({
    required this.title,
    required this.message,
    required this.tone,
    this.loading = false,
    this.prominent = false,
  });

  final String title;
  final String message;
  final _MemberTone tone;
  final bool loading;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).height < 900;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _toneColor(tone).withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: _toneColor(tone).withValues(alpha: 0.28)),
          ),
          child: Padding(
            padding: EdgeInsets.all(
              compact
                  ? 8
                  : prominent
                  ? ApSpacing.cardLarge
                  : ApSpacing.cardSmall,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox.square(
                  dimension: compact ? 28 : 34,
                  child: loading
                      ? const Padding(
                          padding: EdgeInsets.all(7),
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(
                          _toneIcon(tone),
                          color: _toneColor(tone),
                          size: compact ? 20 : 23,
                        ),
                ),
                SizedBox(
                  width: compact
                      ? ApSpacing.cardSmall / 2
                      : ApSpacing.cardSmall,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: compact
                            ? Theme.of(context).textTheme.labelMedium
                            : Theme.of(context).textTheme.labelLarge,
                      ),
                      Text(
                        message,
                        style:
                            (compact
                                    ? Theme.of(context).textTheme.bodySmall
                                          ?.copyWith(fontSize: 11, height: 1.2)
                                    : Theme.of(context).textTheme.bodySmall)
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
    );
  }
}

final class _MemberSurface extends StatelessWidget {
  const _MemberSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).height >= 900) {
      return ApTrustIdentityFormSurface(child: child);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        borderRadius: BorderRadius.circular(ApRadius.card),
        border: Border.all(color: ApColorTokens.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: child),
    );
  }
}

enum _MemberTone { neutral, success, warning, danger }

final class _MemberVisualCopy {
  const _MemberVisualCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.noticeTitle,
    required this.noticeMessage,
    required this.primaryAction,
    required this.secondaryAction,
    required this.tone,
  });

  final String overline;
  final String title;
  final String message;
  final String noticeTitle;
  final String noticeMessage;
  final String primaryAction;
  final String secondaryAction;
  final _MemberTone tone;
}

_MemberVisualCopy _copyFor(
  AppLocalizations copy,
  FamilyMemberDetailVisualState visualState,
  FamilyMemberDetailModel model,
) {
  final String name =
      model.snapshot?.displayName ?? copy.familyMemberDetailGenericName;
  return switch (visualState) {
    FamilyMemberDetailVisualState.standard => _MemberVisualCopy(
      overline: copy.familyMemberDetailDefaultOverline,
      title: copy.familyMemberDetailDefaultTitle(name),
      message: copy.familyMemberDetailDefaultMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailSaveAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.neutral,
    ),
    FamilyMemberDetailVisualState.loading => _MemberVisualCopy(
      overline: copy.familyMemberDetailLoadingOverline,
      title: copy.familyMemberDetailLoadingTitle,
      message: copy.familyMemberDetailLoadingMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailLoadingTitle,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.neutral,
    ),
    FamilyMemberDetailVisualState.success => _MemberVisualCopy(
      overline: copy.familyMemberDetailSuccessOverline,
      title: model.operation == FamilyMemberDetailOperation.revoke
          ? copy.familyMemberDetailRevokeSuccessTitle
          : copy.familyMemberDetailUpdateSuccessTitle,
      message: model.operation == FamilyMemberDetailOperation.revoke
          ? copy.familyMemberDetailRevokeSuccessMessage
          : copy.familyMemberDetailUpdateSuccessMessage,
      noticeTitle: copy.familyMemberDetailSuccessOverline,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailDoneAction,
      secondaryAction: '',
      tone: _MemberTone.success,
    ),
    FamilyMemberDetailVisualState.recoverable => _MemberVisualCopy(
      overline: copy.familyMemberDetailRecoverableOverline,
      title: copy.familyMemberDetailRecoverableTitle,
      message: copy.familyMemberDetailRecoverableMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailRecoverableMessage,
      primaryAction: copy.familyMemberDetailRetryAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.warning,
    ),
    FamilyMemberDetailVisualState.blocking => _MemberVisualCopy(
      overline: copy.familyMemberDetailBlockingOverline,
      title: copy.familyMemberDetailBlockingTitle,
      message: copy.familyMemberDetailBlockingMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailBlockingMessage,
      primaryAction: copy.familyMemberDetailBackAction,
      secondaryAction: copy.familyMemberDetailHelpAction,
      tone: _MemberTone.danger,
    ),
    FamilyMemberDetailVisualState.offline => _MemberVisualCopy(
      overline: copy.familyMemberDetailOfflineOverline,
      title: copy.familyMemberDetailOfflineTitle,
      message: copy.familyMemberDetailOfflineMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailReconnectAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.warning,
    ),
    FamilyMemberDetailVisualState.permissionRequired => _MemberVisualCopy(
      overline: copy.familyMemberDetailVerifyOverline,
      title: copy.familyMemberDetailVerifyTitle,
      message: copy.familyMemberDetailVerifyMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailVerifyMessage,
      primaryAction: copy.familyMemberDetailVerifyAction,
      secondaryAction: copy.familyMemberDetailKeepAccessAction,
      tone: _MemberTone.warning,
    ),
    FamilyMemberDetailVisualState.permissionDenied => _MemberVisualCopy(
      overline: copy.familyMemberDetailDeniedOverline,
      title: copy.familyMemberDetailDeniedTitle,
      message: copy.familyMemberDetailDeniedMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailDeniedMessage,
      primaryAction: copy.familyMemberDetailBackAction,
      secondaryAction: copy.familyMemberDetailHelpAction,
      tone: _MemberTone.danger,
    ),
    FamilyMemberDetailVisualState.sessionExpired => _MemberVisualCopy(
      overline: copy.familyMemberDetailExpiredOverline,
      title: copy.familyMemberDetailExpiredTitle,
      message: copy.familyMemberDetailExpiredMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailSignInAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.warning,
    ),
    FamilyMemberDetailVisualState.readOnly => _MemberVisualCopy(
      overline: copy.familyMemberDetailReadOnlyOverline,
      title: copy.familyMemberDetailReadOnlyTitle,
      message: copy.familyMemberDetailReadOnlyMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailBackAction,
      secondaryAction: copy.familyMemberDetailHelpAction,
      tone: _MemberTone.neutral,
    ),
    FamilyMemberDetailVisualState.confirmation => _MemberVisualCopy(
      overline: copy.familyMemberDetailConfirmationOverline,
      title: copy.familyMemberDetailConfirmationTitle,
      message: copy.familyMemberDetailConfirmationMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailConfirmationMessage,
      primaryAction: copy.familyMemberDetailConfirmAction,
      secondaryAction: copy.familyMemberDetailEditAction,
      tone: _MemberTone.success,
    ),
    FamilyMemberDetailVisualState.destructiveConfirmation => _MemberVisualCopy(
      overline: copy.familyMemberDetailRevokeOverline,
      title: copy.familyMemberDetailRevokeTitle,
      message: copy.familyMemberDetailRevokeMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailNoChangeMessage,
      primaryAction: copy.familyMemberDetailRevokeAction,
      secondaryAction: copy.familyMemberDetailKeepAccessAction,
      tone: _MemberTone.danger,
    ),
    FamilyMemberDetailVisualState.reducedMotion => _MemberVisualCopy(
      overline: copy.familyMemberDetailDefaultOverline,
      title: copy.familyMemberDetailDefaultTitle(name),
      message: copy.familyMemberDetailDefaultMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailReducedMotionNotice,
      primaryAction: copy.familyMemberDetailSaveAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.neutral,
    ),
    FamilyMemberDetailVisualState.largeText => _MemberVisualCopy(
      overline: copy.familyMemberDetailDefaultOverline,
      title: copy.familyMemberDetailDefaultTitle(name),
      message: copy.familyMemberDetailDefaultMessage,
      noticeTitle: copy.familyMemberDetailNoChangeTitle,
      noticeMessage: copy.familyMemberDetailLargeTextNotice,
      primaryAction: copy.familyMemberDetailSaveAction,
      secondaryAction: copy.familyMemberDetailBackAction,
      tone: _MemberTone.neutral,
    ),
  };
}

String _roleLabel(AppLocalizations copy, FamilyMemberRole role) =>
    switch (role) {
      FamilyMemberRole.caregiver => copy.familyMemberDetailCaregiverRole,
      FamilyMemberRole.familyAdmin => copy.familyMemberDetailAdminRole,
      FamilyMemberRole.accountOwner => copy.familyMemberDetailCurrentRoleLabel,
    };

String _initials(String value) {
  final List<String> words = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((String word) => word.isNotEmpty)
      .toList(growable: false);
  if (words.isEmpty) {
    return '•';
  }
  return words.take(2).map((String word) => word[0].toUpperCase()).join();
}

Color _toneColor(_MemberTone tone) => switch (tone) {
  _MemberTone.neutral => ApColorTokens.teal,
  _MemberTone.success => ApColorTokens.teal,
  _MemberTone.warning => ApColorTokens.orange,
  _MemberTone.danger => ApColorTokens.coral,
};

IconData _toneIcon(_MemberTone tone) => switch (tone) {
  _MemberTone.neutral => Icons.info_outline_rounded,
  _MemberTone.success => Icons.check_rounded,
  _MemberTone.warning => Icons.info_outline_rounded,
  _MemberTone.danger => Icons.priority_high_rounded,
};
