import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/family_member_directory/application/family_member_directory_controller.dart';
import 'package:family_mobile/features/household/family_member_directory/domain/family_member_directory.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class FamilyMemberDirectoryScreen extends ConsumerStatefulWidget {
  const FamilyMemberDirectoryScreen({
    required this.routeContext,
    required this.returnState,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onInvite,
    required this.onMemberSelected,
    required this.onInvitationSelected,
    super.key,
  });

  final FamilyMemberDirectoryContext routeContext;
  final FamilyMemberDirectoryReturnState returnState;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final VoidCallback onInvite;
  final ValueChanged<FamilyMemberSummary> onMemberSelected;
  final ValueChanged<PendingFamilyInvitationSummary> onInvitationSelected;

  @override
  ConsumerState<FamilyMemberDirectoryScreen> createState() =>
      _FamilyMemberDirectoryScreenState();
}

final class _FamilyMemberDirectoryScreenState
    extends ConsumerState<FamilyMemberDirectoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_begin());
    });
  }

  @override
  void didUpdateWidget(FamilyMemberDirectoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext ||
        oldWidget.returnState != widget.returnState) {
      unawaited(_begin());
    }
  }

  Future<void> _begin() async {
    if (!mounted) {
      return;
    }
    final FamilyMemberDirectoryController controller = ref.read(
      familyMemberDirectoryControllerProvider.notifier,
    );
    controller.begin(widget.routeContext, returnState: widget.returnState);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final FamilyMemberDirectoryModel model = ref.watch(
      familyMemberDirectoryControllerProvider,
    );
    final FamilyMemberDirectoryController controller = ref.read(
      familyMemberDirectoryControllerProvider.notifier,
    );
    final _DirectoryVisualState visualState = _resolveVisualState(
      context,
      model,
    );
    final FamilyMemberDirectorySnapshot? snapshot = _visibleSnapshot(model);
    final bool stableManagement =
        visualState == _DirectoryVisualState.standard ||
        visualState == _DirectoryVisualState.empty ||
        visualState == _DirectoryVisualState.success ||
        visualState == _DirectoryVisualState.reducedMotion ||
        visualState == _DirectoryVisualState.largeText;
    return FamilyMemberDirectoryView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: switch (visualState) {
        _DirectoryVisualState.standard ||
        _DirectoryVisualState.empty ||
        _DirectoryVisualState.success ||
        _DirectoryVisualState.reducedMotion ||
        _DirectoryVisualState.largeText =>
          snapshot?.canInvite == true ? widget.onInvite : null,
        _DirectoryVisualState.recoverable ||
        _DirectoryVisualState.offline => () => controller.retry(),
        _DirectoryVisualState.blocking ||
        _DirectoryVisualState.permissionDenied ||
        _DirectoryVisualState.readOnly => widget.onBack,
        _DirectoryVisualState.sessionExpired => widget.onSignIn,
        _DirectoryVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        _DirectoryVisualState.blocking ||
        _DirectoryVisualState.permissionDenied ||
        _DirectoryVisualState.readOnly => widget.onHelp,
        _ => widget.onBack,
      },
      onMemberSelected: stableManagement ? widget.onMemberSelected : null,
      onInvitationSelected: stableManagement
          ? widget.onInvitationSelected
          : null,
    );
  }
}

final class FamilyMemberDirectoryView extends StatelessWidget {
  const FamilyMemberDirectoryView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    required this.onMemberSelected,
    required this.onInvitationSelected,
    super.key,
  });

  final FamilyMemberDirectoryModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final ValueChanged<FamilyMemberSummary>? onMemberSelected;
  final ValueChanged<PendingFamilyInvitationSummary>? onInvitationSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _DirectoryVisualState visualState = _resolveVisualState(
      context,
      model,
    );
    final _DirectoryCopy visualCopy = _directoryCopy(copy, visualState);
    final FamilyMemberDirectorySnapshot? snapshot = _visibleSnapshot(model);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustHouseholdHeader(
            backSemanticLabel: copy.familyMembersBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.familyMembersHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApStateView<FamilyMemberDirectorySnapshot>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<FamilyMemberDirectorySnapshot> state,
                ) => ApStateTransition(
                  duration: ApMotionTokens.component,
                  child: _DirectoryBody(
                    key: ValueKey<String>(visualState.name),
                    visualState: visualState,
                    visualCopy: visualCopy,
                    snapshot: snapshot,
                    stageSemanticLabel: copy.familyMembersStageLabel,
                    membersTitle: copy.familyMembersActiveTitle,
                    adultsLabel: copy.familyMembersAdultsLabel,
                    pendingTitle: copy.familyMembersPendingTitle,
                    invitationsLabel: copy.familyMembersInvitationsLabel,
                    pendingEmptyTitle: copy.familyMembersPendingEmptyTitle,
                    pendingEmptyMessage: copy.familyMembersPendingEmptyMessage,
                    activeStatus: copy.familyMembersActiveStatus,
                    pendingStatus: copy.familyMembersPendingStatus,
                    viewAction: copy.familyMembersViewAction,
                    currentAccountLabel: copy.familyMembersCurrentAccountLabel,
                    accountSeparationNote:
                        copy.familyMembersAccountSeparationNote,
                    onPrimary: onPrimary,
                    onSecondary: onSecondary,
                    onMemberSelected: onMemberSelected,
                    onInvitationSelected: onInvitationSelected,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

final class _DirectoryBody extends StatelessWidget {
  const _DirectoryBody({
    required this.visualState,
    required this.visualCopy,
    required this.snapshot,
    required this.stageSemanticLabel,
    required this.membersTitle,
    required this.adultsLabel,
    required this.pendingTitle,
    required this.invitationsLabel,
    required this.pendingEmptyTitle,
    required this.pendingEmptyMessage,
    required this.activeStatus,
    required this.pendingStatus,
    required this.viewAction,
    required this.currentAccountLabel,
    required this.accountSeparationNote,
    required this.onPrimary,
    required this.onSecondary,
    required this.onMemberSelected,
    required this.onInvitationSelected,
    super.key,
  });

  final _DirectoryVisualState visualState;
  final _DirectoryCopy visualCopy;
  final FamilyMemberDirectorySnapshot? snapshot;
  final String stageSemanticLabel;
  final String membersTitle;
  final String adultsLabel;
  final String pendingTitle;
  final String invitationsLabel;
  final String pendingEmptyTitle;
  final String pendingEmptyMessage;
  final String activeStatus;
  final String pendingStatus;
  final String viewAction;
  final String currentAccountLabel;
  final String accountSeparationNote;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final ValueChanged<FamilyMemberSummary>? onMemberSelected;
  final ValueChanged<PendingFamilyInvitationSummary>? onInvitationSelected;

  bool get _hideProjection =>
      visualState == _DirectoryVisualState.blocking ||
      visualState == _DirectoryVisualState.permissionDenied ||
      visualState == _DirectoryVisualState.sessionExpired;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final bool sideBySide =
          constraints.maxWidth >= ApBreakpoints.medium &&
          MediaQuery.sizeOf(context).height < 960 &&
          !largeText;
      final Widget introduction = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!largeText)
            _CareCircleStage(
              semanticLabel: stageSemanticLabel,
              tone: _toneFor(visualState),
            ),
          if (!largeText) const SizedBox(height: ApSpacing.cardSmall),
          _DirectoryHeading(copy: visualCopy),
        ],
      );
      final Widget details = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (visualState == _DirectoryVisualState.loading)
            _DirectoryLoading(semanticLabel: visualCopy.message)
          else if (!_hideProjection && snapshot != null)
            _DirectoryListCard(
              snapshot: snapshot!,
              membersTitle: membersTitle,
              adultsLabel: adultsLabel,
              pendingTitle: pendingTitle,
              invitationsLabel: invitationsLabel,
              pendingEmptyTitle: pendingEmptyTitle,
              pendingEmptyMessage: pendingEmptyMessage,
              activeStatus: activeStatus,
              pendingStatus: pendingStatus,
              viewAction: viewAction,
              currentAccountLabel: currentAccountLabel,
              allowDetails:
                  visualState != _DirectoryVisualState.offline &&
                  visualState != _DirectoryVisualState.recoverable &&
                  visualState != _DirectoryVisualState.readOnly,
              onMemberSelected: onMemberSelected,
              onInvitationSelected: onInvitationSelected,
            ),
          const SizedBox(height: ApSpacing.cardSmall),
          _DirectoryAssurance(
            icon: _assuranceIcon(visualState),
            title: visualCopy.assuranceTitle,
            message: snapshot == null
                ? visualCopy.assuranceMessage
                : '${visualCopy.assuranceMessage} '
                      '${_formatUpdatedAt(context, snapshot!.updatedAtUtc)}',
            tone: _toneFor(visualState),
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
                  label: visualCopy.primary,
                  loading: visualState == _DirectoryVisualState.loading,
                  loadingSemanticLabel: visualCopy.primary,
                  trailingIcon: visualState == _DirectoryVisualState.loading
                      ? null
                      : _primaryIcon(visualState),
                  onPressed: onPrimary,
                  minimumHeight: ApComponentTokens.buttonMinHeight,
                ),
                const SizedBox(height: ApSpacing.ctaGap),
                ApTertiaryButton(
                  label: visualCopy.secondary,
                  onPressed: onSecondary,
                ),
                Text(
                  accountSeparationNote,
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

      if (sideBySide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: introduction),
            const SizedBox(width: ApSpacing.groupLarge),
            Expanded(child: details),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          introduction,
          const SizedBox(height: ApSpacing.cardSmall),
          details,
        ],
      );
    },
  );
}

final class _CareCircleStage extends StatelessWidget {
  const _CareCircleStage({required this.semanticLabel, required this.tone});

  final String semanticLabel;
  final Color tone;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: SizedBox(
        height: ApComponentTokens.stateIconSize * 2.5,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: ApLayoutTokens.readableMaxWidth / 2,
              height: ApComponentTokens.stateIconSize * 1.7,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(ApRadius.stage),
                border: Border.all(color: tone.withValues(alpha: 0.24)),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _PersonNode(
                  icon: Icons.person_rounded,
                  color: ApColorTokens.blue,
                  small: true,
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                _PersonNode(
                  icon: Icons.person_rounded,
                  color: ApColorTokens.navy,
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                _PersonNode(
                  icon: Icons.person_rounded,
                  color: ApColorTokens.blue,
                  small: true,
                ),
              ],
            ),
            Positioned(
              right: ApSpacing.groupLarge,
              top: ApSpacing.cardSmall / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ApColorTokens.warmCanvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: ApColorTokens.surface),
                ),
                child: SizedBox.square(
                  dimension: ApComponentTokens.progressSize * 1.7,
                  child: Icon(
                    Icons.add_rounded,
                    color: ApColorTokens.orange,
                    size: ApComponentTokens.progressSize,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

final class _PersonNode extends StatelessWidget {
  const _PersonNode({
    required this.icon,
    required this.color,
    this.small = false,
  });

  final IconData icon;
  final Color color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final double size = small
        ? ApComponentTokens.buttonMinHeight
        : ApComponentTokens.stateIconSize * 1.5;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(ApRadius.input),
        border: Border.all(color: ApColorTokens.surface),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.ink.withValues(alpha: 0.10),
            blurRadius: ApSpacing.cardSmall,
            offset: Offset(0, ApSpacing.cardSmall / 2),
          ),
        ],
      ),
      child: Icon(icon, color: ApColorTokens.surface),
    );
  }
}

final class _DirectoryHeading extends StatelessWidget {
  const _DirectoryHeading({required this.copy});

  final _DirectoryCopy copy;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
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
              letterSpacing: 1.2,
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
            ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
      ),
    ),
  );
}

final class _DirectoryLoading extends StatelessWidget {
  const _DirectoryLoading({required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: ApLayoutTokens.readableMaxWidth,
    ),
    child: Column(
      children: <Widget>[
        ApSkeletonBlock(semanticLabel: semanticLabel, height: 64),
        const SizedBox(height: ApSpacing.cardSmall),
        ApSkeletonBlock(semanticLabel: semanticLabel, height: 156),
        const SizedBox(height: ApSpacing.cardSmall),
        ApSkeletonBlock(semanticLabel: semanticLabel, height: 88),
      ],
    ),
  );
}

final class _DirectoryListCard extends StatelessWidget {
  const _DirectoryListCard({
    required this.snapshot,
    required this.membersTitle,
    required this.adultsLabel,
    required this.pendingTitle,
    required this.invitationsLabel,
    required this.pendingEmptyTitle,
    required this.pendingEmptyMessage,
    required this.activeStatus,
    required this.pendingStatus,
    required this.viewAction,
    required this.currentAccountLabel,
    required this.allowDetails,
    required this.onMemberSelected,
    required this.onInvitationSelected,
  });

  final FamilyMemberDirectorySnapshot snapshot;
  final String membersTitle;
  final String adultsLabel;
  final String pendingTitle;
  final String invitationsLabel;
  final String pendingEmptyTitle;
  final String pendingEmptyMessage;
  final String activeStatus;
  final String pendingStatus;
  final String viewAction;
  final String currentAccountLabel;
  final bool allowDetails;
  final ValueChanged<FamilyMemberSummary>? onMemberSelected;
  final ValueChanged<PendingFamilyInvitationSummary>? onInvitationSelected;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: ApLayoutTokens.readableMaxWidth,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        borderRadius: BorderRadius.circular(ApRadius.card),
        border: Border.all(color: ApColorTokens.border),
      ),
      child: Column(
        children: <Widget>[
          _GroupHeading(
            title: membersTitle,
            count: '${snapshot.members.length} $adultsLabel',
          ),
          for (final FamilyMemberSummary member in snapshot.members)
            _MemberRow(
              member: member,
              activeStatus: activeStatus,
              viewAction: viewAction,
              currentAccountLabel: currentAccountLabel,
              showAction: allowDetails && !snapshot.selfOnly,
              onSelected: onMemberSelected,
            ),
          if (!snapshot.selfOnly) ...<Widget>[
            Divider(height: 1, color: ApColorTokens.border),
            _GroupHeading(
              title: pendingTitle,
              count: '${snapshot.pendingInvitations.length} $invitationsLabel',
              accent: ApColorTokens.coral,
            ),
            if (snapshot.pendingInvitations.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ApSpacing.cardSmall,
                  0,
                  ApSpacing.cardSmall,
                  ApSpacing.cardSmall,
                ),
                child: _EmptyInvitations(
                  title: pendingEmptyTitle,
                  message: pendingEmptyMessage,
                ),
              )
            else
              for (final PendingFamilyInvitationSummary invitation
                  in snapshot.pendingInvitations)
                _InvitationRow(
                  invitation: invitation,
                  pendingStatus: pendingStatus,
                  viewAction: viewAction,
                  showAction: allowDetails,
                  onSelected: onInvitationSelected,
                ),
          ],
        ],
      ),
    ),
  );
}

final class _GroupHeading extends StatelessWidget {
  const _GroupHeading({required this.title, required this.count, this.accent});

  final String title;
  final String count;
  final Color? accent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(ApSpacing.cardSmall),
    child: LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget titleWidget = Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: ApColorTokens.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
        final Widget countWidget = Text(
          count,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: accent ?? ApColorTokens.navy),
        );
        final bool stack =
            MediaQuery.textScalerOf(context).scale(1) >= 1.7 ||
            constraints.maxWidth < 280;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              titleWidget,
              const SizedBox(height: ApSpacing.cardSmall / 2),
              countWidget,
            ],
          );
        }
        return Row(
          children: <Widget>[
            Expanded(child: titleWidget),
            const SizedBox(width: ApSpacing.cardSmall / 2),
            countWidget,
          ],
        );
      },
    ),
  );
}

final class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.activeStatus,
    required this.viewAction,
    required this.currentAccountLabel,
    required this.showAction,
    required this.onSelected,
  });

  final FamilyMemberSummary member;
  final String activeStatus;
  final String viewAction;
  final String currentAccountLabel;
  final bool showAction;
  final ValueChanged<FamilyMemberSummary>? onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String label = member.isCurrentAccount
        ? currentAccountLabel
        : member.displayName!;
    return _DirectoryRow(
      initials: _initials(label),
      title: label,
      description: _roleDescription(copy, member.role),
      status: activeStatus,
      tone: ApColorTokens.teal,
      actionLabel: showAction ? viewAction : null,
      onPressed: showAction && onSelected != null
          ? () => onSelected!(member)
          : null,
    );
  }
}

final class _InvitationRow extends StatelessWidget {
  const _InvitationRow({
    required this.invitation,
    required this.pendingStatus,
    required this.viewAction,
    required this.showAction,
    required this.onSelected,
  });

  final PendingFamilyInvitationSummary invitation;
  final String pendingStatus;
  final String viewAction;
  final bool showAction;
  final ValueChanged<PendingFamilyInvitationSummary>? onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return _DirectoryRow(
      initials: _initials(invitation.maskedRecipient),
      title: invitation.maskedRecipient,
      description:
          '${_roleLabel(copy, invitation.role)} · '
          '${copy.familyMembersRespondByLabel} '
          '${_formatDateTime(context, invitation.expiresAtUtc)}',
      status: pendingStatus,
      tone: ApColorTokens.orange,
      actionLabel: showAction ? viewAction : null,
      onPressed: showAction && onSelected != null
          ? () => onSelected!(invitation)
          : null,
    );
  }
}

final class _DirectoryRow extends StatelessWidget {
  const _DirectoryRow({
    required this.initials,
    required this.title,
    required this.description,
    required this.status,
    required this.tone,
    required this.actionLabel,
    required this.onPressed,
  });

  final String initials;
  final String title;
  final String description;
  final String status;
  final Color tone;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$title. $description. $status.',
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ApSpacing.cardSmall,
          0,
          ApSpacing.cardSmall,
          ApSpacing.cardSmall,
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool stackAction =
                constraints.maxWidth < ApBreakpoints.compact &&
                MediaQuery.textScalerOf(context).scale(1) >= 1.5;
            final Widget identity = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: ApComponentTokens.buttonMinHeight,
                  height: ApComponentTokens.buttonMinHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(ApRadius.input),
                  ),
                  child: Text(
                    initials,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: ApColorTokens.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: ApColorTokens.navy,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
                        ),
                      ),
                      const SizedBox(height: ApSpacing.cardSmall / 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.circle,
                            color: tone,
                            size: ApComponentTokens.progressStroke * 3,
                          ),
                          const SizedBox(width: ApSpacing.cardSmall / 2),
                          Flexible(
                            child: Text(
                              status,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: ApColorTokens.softInk),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
            final Widget? action = actionLabel == null
                ? null
                : ApTertiaryButton(label: actionLabel!, onPressed: onPressed);
            if (stackAction) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[identity, if (action != null) action],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(child: identity),
                if (action != null) action,
              ],
            );
          },
        ),
      ),
    ),
  );
}

final class _EmptyInvitations extends StatelessWidget {
  const _EmptyInvitations({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(ApSpacing.cardSmall),
    decoration: BoxDecoration(
      color: ApColorTokens.canvas,
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(Icons.mark_email_read_outlined, color: ApColorTokens.teal),
        const SizedBox(width: ApSpacing.cardSmall / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
    ),
  );
}

final class _DirectoryAssurance extends StatelessWidget {
  const _DirectoryAssurance({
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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      maxWidth: ApLayoutTokens.readableMaxWidth,
    ),
    child: Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(ApSpacing.cardSmall),
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: tone.withValues(alpha: 0.28)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: tone),
              const SizedBox(width: ApSpacing.cardSmall / 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: ApColorTokens.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

enum _DirectoryVisualState {
  standard,
  loading,
  empty,
  success,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  readOnly,
  reducedMotion,
  largeText,
}

_DirectoryVisualState _resolveVisualState(
  BuildContext context,
  FamilyMemberDirectoryModel model,
) => switch (model.screenState) {
  ApScreenInitial<FamilyMemberDirectorySnapshot>() ||
  ApScreenLoading<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.loading,
  ApScreenRecoverableError<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.recoverable,
  ApScreenBlockingError<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.blocking,
  ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>() ||
  ApScreenOfflineWithoutCache<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.offline,
  ApScreenPermissionDenied<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.permissionDenied,
  ApScreenSessionExpired<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.sessionExpired,
  ApScreenReadOnly<FamilyMemberDirectorySnapshot>() =>
    _DirectoryVisualState.readOnly,
  ApScreenContent<FamilyMemberDirectorySnapshot>()
      when model.returnState ==
          FamilyMemberDirectoryReturnState.invitationCreated =>
    _DirectoryVisualState.success,
  ApScreenContent<FamilyMemberDirectorySnapshot>(:final value)
      when value.pendingInvitations.isEmpty =>
    _DirectoryVisualState.empty,
  _ when MediaQuery.textScalerOf(context).scale(1) >= 1.7 =>
    _DirectoryVisualState.largeText,
  _ when MediaQuery.disableAnimationsOf(context) =>
    _DirectoryVisualState.reducedMotion,
  _ => _DirectoryVisualState.standard,
};

FamilyMemberDirectorySnapshot? _visibleSnapshot(
  FamilyMemberDirectoryModel model,
) => switch (model.screenState) {
  ApScreenContent<FamilyMemberDirectorySnapshot>(:final value) => value,
  ApScreenOfflineWithCache<FamilyMemberDirectorySnapshot>(:final value) =>
    value,
  ApScreenReadOnly<FamilyMemberDirectorySnapshot>(value: final value) => value,
  ApScreenRecoverableError<FamilyMemberDirectorySnapshot>() => model.lastKnown,
  _ => null,
};

final class _DirectoryCopy {
  const _DirectoryCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.assuranceTitle,
    required this.assuranceMessage,
    required this.primary,
    required this.secondary,
  });

  final String overline;
  final String title;
  final String message;
  final String assuranceTitle;
  final String assuranceMessage;
  final String primary;
  final String secondary;
}

_DirectoryCopy _directoryCopy(
  AppLocalizations copy,
  _DirectoryVisualState state,
) => switch (state) {
  _DirectoryVisualState.standard ||
  _DirectoryVisualState.reducedMotion ||
  _DirectoryVisualState.largeText => _DirectoryCopy(
    overline: copy.familyMembersDefaultOverline,
    title: copy.familyMembersDefaultTitle,
    message: copy.familyMembersDefaultMessage,
    assuranceTitle: copy.familyMembersUpdatedTitle,
    assuranceMessage: copy.familyMembersUpdatedMessage,
    primary: copy.familyMembersInviteAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.loading => _DirectoryCopy(
    overline: copy.familyMembersLoadingOverline,
    title: copy.familyMembersLoadingTitle,
    message: copy.familyMembersLoadingMessage,
    assuranceTitle: copy.familyMembersNoChangeTitle,
    assuranceMessage: copy.familyMembersNoChangeMessage,
    primary: copy.familyMembersLoadingAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.empty => _DirectoryCopy(
    overline: copy.familyMembersEmptyOverline,
    title: copy.familyMembersDefaultTitle,
    message: copy.familyMembersEmptyMessage,
    assuranceTitle: copy.familyMembersUpdatedTitle,
    assuranceMessage: copy.familyMembersUpdatedMessage,
    primary: copy.familyMembersInviteAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.success => _DirectoryCopy(
    overline: copy.familyMembersSuccessOverline,
    title: copy.familyMembersSuccessTitle,
    message: copy.familyMembersSuccessMessage,
    assuranceTitle: copy.familyMembersPendingAccessTitle,
    assuranceMessage: copy.familyMembersPendingAccessMessage,
    primary: copy.familyMembersInviteAnotherAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.recoverable => _DirectoryCopy(
    overline: copy.familyMembersRecoverableOverline,
    title: copy.familyMembersRecoverableTitle,
    message: copy.familyMembersRecoverableMessage,
    assuranceTitle: copy.familyMembersSavedCopyTitle,
    assuranceMessage: copy.familyMembersSavedCopyMessage,
    primary: copy.familyMembersRetryAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.blocking => _DirectoryCopy(
    overline: copy.familyMembersBlockingOverline,
    title: copy.familyMembersBlockingTitle,
    message: copy.familyMembersBlockingMessage,
    assuranceTitle: copy.familyMembersNoChangeTitle,
    assuranceMessage: copy.familyMembersNoChangeMessage,
    primary: copy.familyMembersBackAction,
    secondary: copy.familyMembersHelpAction,
  ),
  _DirectoryVisualState.offline => _DirectoryCopy(
    overline: copy.familyMembersOfflineOverline,
    title: copy.familyMembersOfflineTitle,
    message: copy.familyMembersOfflineMessage,
    assuranceTitle: copy.familyMembersSavedCopyTitle,
    assuranceMessage: copy.familyMembersSavedCopyMessage,
    primary: copy.familyMembersReconnectAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.permissionDenied => _DirectoryCopy(
    overline: copy.familyMembersDeniedOverline,
    title: copy.familyMembersDeniedTitle,
    message: copy.familyMembersDeniedMessage,
    assuranceTitle: copy.familyMembersNoChangeTitle,
    assuranceMessage: copy.familyMembersNoChangeMessage,
    primary: copy.familyMembersBackAction,
    secondary: copy.familyMembersHelpAction,
  ),
  _DirectoryVisualState.sessionExpired => _DirectoryCopy(
    overline: copy.familyMembersExpiredOverline,
    title: copy.familyMembersExpiredTitle,
    message: copy.familyMembersExpiredMessage,
    assuranceTitle: copy.familyMembersNoChangeTitle,
    assuranceMessage: copy.familyMembersNoChangeMessage,
    primary: copy.familyMembersSignInAction,
    secondary: copy.familyMembersBackAction,
  ),
  _DirectoryVisualState.readOnly => _DirectoryCopy(
    overline: copy.familyMembersReadOnlyOverline,
    title: copy.familyMembersReadOnlyTitle,
    message: copy.familyMembersReadOnlyMessage,
    assuranceTitle: copy.familyMembersReadOnlyAssuranceTitle,
    assuranceMessage: copy.familyMembersReadOnlyAssuranceMessage,
    primary: copy.familyMembersBackAction,
    secondary: copy.familyMembersHelpAction,
  ),
};

String _roleLabel(AppLocalizations copy, FamilyMemberRole role) =>
    switch (role) {
      FamilyMemberRole.accountOwner => copy.familyMembersOwnerRole,
      FamilyMemberRole.familyAdmin => copy.familyMembersAdminRole,
      FamilyMemberRole.caregiver => copy.familyMembersCaregiverRole,
    };

String _roleDescription(AppLocalizations copy, FamilyMemberRole role) =>
    switch (role) {
      FamilyMemberRole.accountOwner => copy.familyMembersOwnerDescription,
      FamilyMemberRole.familyAdmin => copy.familyMembersAdminDescription,
      FamilyMemberRole.caregiver => copy.familyMembersCaregiverDescription,
    };

String _initials(String label) {
  final String local = label.split('@').first.trim();
  final List<String> parts = local
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) {
    return '•';
  }
  if (parts.length == 1) {
    return parts.first.characters.take(2).toString().toUpperCase();
  }
  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}

String _formatDateTime(BuildContext context, DateTime utc) {
  final DateTime local = utc.toLocal();
  final MaterialLocalizations localizations = MaterialLocalizations.of(context);
  return '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local))}, '
      '${localizations.formatMediumDate(local)}';
}

String _formatUpdatedAt(BuildContext context, DateTime utc) =>
    _formatDateTime(context, utc);

Color _toneFor(_DirectoryVisualState state) => switch (state) {
  _DirectoryVisualState.recoverable ||
  _DirectoryVisualState.offline => ApColorTokens.orange,
  _DirectoryVisualState.blocking ||
  _DirectoryVisualState.permissionDenied => ApColorTokens.coral,
  _DirectoryVisualState.sessionExpired => ApColorTokens.blue,
  _ => ApColorTokens.teal,
};

IconData _assuranceIcon(_DirectoryVisualState state) => switch (state) {
  _DirectoryVisualState.recoverable ||
  _DirectoryVisualState.offline => Icons.schedule_rounded,
  _DirectoryVisualState.blocking ||
  _DirectoryVisualState.permissionDenied => Icons.shield_outlined,
  _DirectoryVisualState.sessionExpired => Icons.lock_clock_outlined,
  _DirectoryVisualState.success => Icons.mark_email_read_outlined,
  _ => Icons.check_rounded,
};

IconData _primaryIcon(_DirectoryVisualState state) => switch (state) {
  _DirectoryVisualState.recoverable ||
  _DirectoryVisualState.offline => Icons.refresh_rounded,
  _DirectoryVisualState.sessionExpired => Icons.login_rounded,
  _DirectoryVisualState.blocking ||
  _DirectoryVisualState.permissionDenied ||
  _DirectoryVisualState.readOnly => Icons.arrow_back_rounded,
  _ => Icons.person_add_alt_1_rounded,
};
