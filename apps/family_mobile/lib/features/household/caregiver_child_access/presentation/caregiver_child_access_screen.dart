import 'dart:async';
import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/caregiver_child_access/application/caregiver_child_access_controller.dart';
import 'package:family_mobile/features/household/caregiver_child_access/domain/caregiver_child_access.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class CaregiverChildAccessScreen extends ConsumerStatefulWidget {
  const CaregiverChildAccessScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onRecentAuthentication,
    required this.onCreateProfile,
    required this.onCompleted,
    super.key,
  });

  final CaregiverChildAccessContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final VoidCallback onRecentAuthentication;
  final VoidCallback onCreateProfile;
  final ValueChanged<CaregiverChildAccessReceipt> onCompleted;

  @override
  ConsumerState<CaregiverChildAccessScreen> createState() =>
      _CaregiverChildAccessScreenState();
}

final class _CaregiverChildAccessScreenState
    extends ConsumerState<CaregiverChildAccessScreen> {
  CaregiverChildAccessReceipt? _receipt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_begin());
    });
  }

  @override
  void didUpdateWidget(CaregiverChildAccessScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      unawaited(_begin());
    }
  }

  Future<void> _begin() async {
    if (!mounted) {
      return;
    }
    _receipt = null;
    final CaregiverChildAccessController controller = ref.read(
      caregiverChildAccessControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final CaregiverChildAccessModel model = ref.watch(
      caregiverChildAccessControllerProvider,
    );
    final CaregiverChildAccessController controller = ref.read(
      caregiverChildAccessControllerProvider.notifier,
    );
    final _AccessVisualState visualState = _resolveVisualState(context, model);
    return CaregiverChildAccessView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: switch (visualState) {
        _AccessVisualState.standard ||
        _AccessVisualState.reducedMotion ||
        _AccessVisualState.largeText =>
          model.hasChanges ? controller.review : null,
        _AccessVisualState.confirmation => () async {
          final CaregiverChildAccessReceipt? receipt = await controller
              .submit();
          if (receipt != null && mounted) {
            setState(() => _receipt = receipt);
          }
        },
        _AccessVisualState.success =>
          _receipt == null
              ? widget.onBack
              : () => widget.onCompleted(_receipt!),
        _AccessVisualState.empty => widget.onCreateProfile,
        _AccessVisualState.recoverable ||
        _AccessVisualState.offline => () => controller.retry(),
        _AccessVisualState.blocking ||
        _AccessVisualState.permissionDenied ||
        _AccessVisualState.readOnly => widget.onBack,
        _AccessVisualState.sessionExpired =>
          model.failureReason ==
                  CaregiverChildAccessFailureReason.recentAuthenticationRequired
              ? widget.onRecentAuthentication
              : widget.onSignIn,
        _AccessVisualState.loading => null,
      },
      onSecondary: switch (visualState) {
        _AccessVisualState.confirmation => controller.edit,
        _AccessVisualState.success => controller.edit,
        _AccessVisualState.blocking ||
        _AccessVisualState.permissionDenied ||
        _AccessVisualState.readOnly => widget.onHelp,
        _ => widget.onBack,
      },
      onChildChanged:
          visualState == _AccessVisualState.standard ||
              visualState == _AccessVisualState.reducedMotion ||
              visualState == _AccessVisualState.largeText
          ? controller.toggleChild
          : null,
    );
  }
}

final class CaregiverChildAccessView extends StatelessWidget {
  const CaregiverChildAccessView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    required this.onChildChanged,
    super.key,
  });

  final CaregiverChildAccessModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final ValueChanged<String>? onChildChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _AccessVisualState visualState = _resolveVisualState(context, model);
    final CaregiverChildAccessSnapshot? snapshot = _visibleSnapshot(model);
    final _AccessCopy visualCopy = _accessCopy(
      copy,
      visualState,
      snapshot,
      model.selectedChildProfileIds.length,
    );
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustHouseholdHeader(
            backSemanticLabel: copy.caregiverChildAccessBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.caregiverChildAccessHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApStateView<CaregiverChildAccessSnapshot>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<CaregiverChildAccessSnapshot> state,
                ) => ApStateTransition(
                  duration: ApMotionTokens.component,
                  child: _AccessBody(
                    key: ValueKey<String>(visualState.name),
                    visualState: visualState,
                    visualCopy: visualCopy,
                    snapshot: snapshot,
                    selectedChildProfileIds: model.selectedChildProfileIds,
                    stageSemanticLabel: copy.caregiverChildAccessStageLabel,
                    caregiverLabel: copy.caregiverChildAccessCaregiverLabel,
                    activeStatus: copy.caregiverChildAccessActiveStatus,
                    profilesTitle: copy.caregiverChildAccessProfilesTitle,
                    selectionAssurance:
                        copy.caregiverChildAccessSelectionAssurance,
                    savedAssurance: copy.caregiverChildAccessSavedAssurance,
                    offlineAssurance: copy.caregiverChildAccessOfflineAssurance,
                    readOnlyAssurance:
                        copy.caregiverChildAccessReadOnlyAssurance,
                    addedTitle: copy.caregiverChildAccessAddedTitle,
                    removedTitle: copy.caregiverChildAccessRemovedTitle,
                    unchangedTitle: copy.caregiverChildAccessUnchangedTitle,
                    noProfilesLabel: copy.caregiverChildAccessNoProfilesLabel,
                    onPrimary: onPrimary,
                    onSecondary: onSecondary,
                    onChildChanged: onChildChanged,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

final class _AccessBody extends StatelessWidget {
  const _AccessBody({
    required this.visualState,
    required this.visualCopy,
    required this.snapshot,
    required this.selectedChildProfileIds,
    required this.stageSemanticLabel,
    required this.caregiverLabel,
    required this.activeStatus,
    required this.profilesTitle,
    required this.selectionAssurance,
    required this.savedAssurance,
    required this.offlineAssurance,
    required this.readOnlyAssurance,
    required this.addedTitle,
    required this.removedTitle,
    required this.unchangedTitle,
    required this.noProfilesLabel,
    required this.onPrimary,
    required this.onSecondary,
    required this.onChildChanged,
    super.key,
  });

  final _AccessVisualState visualState;
  final _AccessCopy visualCopy;
  final CaregiverChildAccessSnapshot? snapshot;
  final Set<String> selectedChildProfileIds;
  final String stageSemanticLabel;
  final String caregiverLabel;
  final String activeStatus;
  final String profilesTitle;
  final String selectionAssurance;
  final String savedAssurance;
  final String offlineAssurance;
  final String readOnlyAssurance;
  final String addedTitle;
  final String removedTitle;
  final String unchangedTitle;
  final String noProfilesLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;
  final ValueChanged<String>? onChildChanged;

  bool get _hideProtectedData =>
      visualState == _AccessVisualState.blocking ||
      visualState == _AccessVisualState.permissionDenied ||
      visualState == _AccessVisualState.sessionExpired;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool loading = visualState == _AccessVisualState.loading;
    final bool showSnapshot = snapshot != null && !_hideProtectedData;
    final bool confirmation = visualState == _AccessVisualState.confirmation;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _AccessOrbit(
              semanticLabel: stageSemanticLabel,
              unnamedProfileLabel: copy.caregiverChildAccessUnnamedProfileLabel,
              snapshot: showSnapshot ? snapshot : null,
              selectedChildProfileIds: selectedChildProfileIds,
              protected: _hideProtectedData,
            ),
            ApTrustIdentityCopy(
              overline: visualCopy.overline,
              title: visualCopy.title,
              message: visualCopy.message,
            ),
            const SizedBox(height: ApSpacing.cardSmall),
            if (loading)
              _LoadingAccessBody(
                semanticLabel: copy.caregiverChildAccessLoadingTitle,
              )
            else if (confirmation && snapshot != null)
              _ConfirmationSurface(
                snapshot: snapshot!,
                selectedChildProfileIds: selectedChildProfileIds,
                caregiverLabel: caregiverLabel,
                addedTitle: addedTitle,
                removedTitle: removedTitle,
                unchangedTitle: unchangedTitle,
                noProfilesLabel: noProfilesLabel,
              )
            else if (showSnapshot)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _CaregiverSummaryCard(
                    caregiverLabel: caregiverLabel,
                    caregiverName: snapshot!.caregiverDisplayName,
                    activeStatus: activeStatus,
                  ),
                  const SizedBox(height: ApSpacing.cardSmall / 2),
                  if (snapshot!.childOptions.isNotEmpty)
                    _ProfileSelectionCard(
                      profilesTitle: profilesTitle,
                      snapshot: snapshot!,
                      selectedChildProfileIds: selectedChildProfileIds,
                      enabled:
                          onChildChanged != null &&
                          visualState != _AccessVisualState.success,
                      onChildChanged: onChildChanged,
                    ),
                ],
              ),
            const SizedBox(height: ApSpacing.cardSmall / 2),
            _AccessAssurance(
              visualState: visualState,
              title: visualCopy.assuranceTitle,
              message: switch (visualState) {
                _AccessVisualState.success => savedAssurance,
                _AccessVisualState.offline => offlineAssurance,
                _AccessVisualState.readOnly => readOnlyAssurance,
                _ =>
                  visualCopy.assuranceMessage.isEmpty
                      ? selectionAssurance
                      : visualCopy.assuranceMessage,
              },
            ),
            const SizedBox(height: ApSpacing.cardSmall / 2),
            _AccessActions(
              visualState: visualState,
              primaryLabel: visualCopy.primary,
              secondaryLabel: visualCopy.secondary,
              onPrimary: onPrimary,
              onSecondary: onSecondary,
            ),
            const SizedBox(height: ApSpacing.cardSmall / 2),
          ],
        ),
      ),
    );
  }
}

final class _AccessOrbit extends StatelessWidget {
  const _AccessOrbit({
    required this.semanticLabel,
    required this.unnamedProfileLabel,
    required this.snapshot,
    required this.selectedChildProfileIds,
    required this.protected,
  });

  final String semanticLabel;
  final String unnamedProfileLabel;
  final CaregiverChildAccessSnapshot? snapshot;
  final Set<String> selectedChildProfileIds;
  final bool protected;

  @override
  Widget build(BuildContext context) {
    final String caregiverInitials = snapshot == null
        ? '•'
        : _initials(snapshot!.caregiverDisplayName);
    final List<String> childInitials =
        snapshot?.childOptions
            .take(2)
            .map(
              (CaregiverChildOption item) =>
                  _initials(_childLabel(item, unnamedProfileLabel)),
            )
            .toList() ??
        <String>['•', '•'];
    while (childInitials.length < 2) {
      childInitials.add('•');
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: MediaQuery.withNoTextScaling(
          child: SizedBox(
            height: ApSpacing.groupLarge * 3.1,
            child: CustomPaint(
              painter: _OrbitPainter(
                orbitColor: ApColorTokens.teal.withValues(alpha: 0.34),
                haloColor: ApColorTokens.blue.withValues(alpha: 0.08),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _OrbitNode(
                    label: childInitials.first,
                    selected:
                        snapshot?.childOptions.isNotEmpty == true &&
                        selectedChildProfileIds.contains(
                          snapshot!.childOptions.first.childProfileId,
                        ),
                  ),
                  SizedBox(width: ApSpacing.cardSmall / 2),
                  _OrbitNode(
                    label: protected ? '•' : caregiverInitials,
                    selected: true,
                    primary: true,
                    protected: protected,
                  ),
                  SizedBox(width: ApSpacing.cardSmall / 2),
                  _OrbitNode(
                    label: childInitials.last,
                    selected:
                        snapshot != null &&
                        snapshot!.childOptions.length > 1 &&
                        selectedChildProfileIds.contains(
                          snapshot!.childOptions[1].childProfileId,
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

final class _OrbitNode extends StatelessWidget {
  const _OrbitNode({
    required this.label,
    required this.selected,
    this.primary = false,
    this.protected = false,
  });

  final String label;
  final bool selected;
  final bool primary;
  final bool protected;

  @override
  Widget build(BuildContext context) {
    final double dimension = primary
        ? ApComponentTokens.buttonMinHeight + ApSpacing.cardSmall
        : ApComponentTokens.buttonMinHeight;
    return Container(
      width: dimension,
      height: dimension,
      padding: EdgeInsets.all(primary ? ApSpacing.cardSmall / 2 : 0),
      decoration: BoxDecoration(
        color: primary ? ApColorTokens.navy : ApColorTokens.surface,
        borderRadius: BorderRadius.circular(
          primary ? ApRadius.card : ApRadius.input,
        ),
        border: Border.all(
          color: selected ? ApColorTokens.teal : ApColorTokens.border,
          width: selected ? 2 : 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.08),
            blurRadius: ApSpacing.cardSmall,
            offset: Offset(0, ApSpacing.cardSmall / 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: protected
          ? Icon(
              Icons.lock_outline_rounded,
              color: ApColorTokens.surface,
              size: ApComponentTokens.progressSize,
            )
          : Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: primary
                    ? ApColorTokens.surface
                    : selected
                    ? ApColorTokens.teal
                    : ApColorTokens.softInk,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

final class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({required this.orbitColor, required this.haloColor});

  final Color orbitColor;
  final Color haloColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      math.min(size.width, size.height) * 0.42,
      Paint()..color = haloColor,
    );
    final Paint orbit = Paint()
      ..color = orbitColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: math.min(size.width, ApLayoutTokens.readableMaxWidth) * 0.62,
        height: size.height * 0.48,
      ),
      orbit,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.23);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: math.min(size.width, ApLayoutTokens.readableMaxWidth) * 0.48,
        height: size.height * 0.82,
      ),
      orbit,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      orbitColor != oldDelegate.orbitColor ||
      haloColor != oldDelegate.haloColor;
}

final class _LoadingAccessBody extends StatelessWidget {
  const _LoadingAccessBody({required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ApSkeletonBlock(
        semanticLabel: semanticLabel,
        height: ApSpacing.groupLarge * 1.6,
      ),
      const SizedBox(height: ApSpacing.cardSmall / 2),
      ApSkeletonBlock(
        semanticLabel: semanticLabel,
        height: ApSpacing.groupLarge * 3.2,
      ),
    ],
  );
}

final class _CaregiverSummaryCard extends StatelessWidget {
  const _CaregiverSummaryCard({
    required this.caregiverLabel,
    required this.caregiverName,
    required this.activeStatus,
  });

  final String caregiverLabel;
  final String caregiverName;
  final String activeStatus;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$caregiverLabel. $caregiverName. $activeStatus.',
    child: ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ApColorTokens.surface,
          borderRadius: BorderRadius.circular(ApRadius.input),
          border: Border.all(color: ApColorTokens.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(ApSpacing.cardSmall),
          child: Row(
            children: <Widget>[
              _ProfileAvatar(
                label: _initials(caregiverName),
                selected: true,
                caregiver: true,
              ),
              const SizedBox(width: ApSpacing.cardSmall / 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      caregiverLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: ApColorTokens.softInk,
                      ),
                    ),
                    Text(
                      caregiverName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: ApColorTokens.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall / 2),
              Flexible(
                child: Text(
                  activeStatus,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: ApColorTokens.teal,
                    fontWeight: FontWeight.w700,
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

final class _ProfileSelectionCard extends StatelessWidget {
  const _ProfileSelectionCard({
    required this.profilesTitle,
    required this.snapshot,
    required this.selectedChildProfileIds,
    required this.enabled,
    required this.onChildChanged,
  });

  final String profilesTitle;
  final CaregiverChildAccessSnapshot snapshot;
  final Set<String> selectedChildProfileIds;
  final bool enabled;
  final ValueChanged<String>? onChildChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface,
        borderRadius: BorderRadius.circular(ApRadius.card),
        border: Border.all(color: ApColorTokens.border),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.05),
            blurRadius: ApSpacing.cardLarge,
            offset: Offset(0, ApSpacing.cardSmall / 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardSmall / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ApSpacing.cardSmall / 2,
                vertical: ApSpacing.cardSmall / 2,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        profilesTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: ApColorTokens.navy,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: ApSpacing.cardSmall / 2),
                  Flexible(
                    child: Text(
                      copy.caregiverChildAccessSelectionSummary(
                        selectedChildProfileIds.length,
                        snapshot.childOptions.length,
                      ),
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: ApColorTokens.softInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final CaregiverChildOption option in snapshot.childOptions)
              _ProfileCheckboxRow(
                option: option,
                selected: selectedChildProfileIds.contains(
                  option.childProfileId,
                ),
                enabled: enabled,
                onChanged: onChildChanged == null
                    ? null
                    : () => onChildChanged!(option.childProfileId),
              ),
          ],
        ),
      ),
    );
  }
}

final class _ProfileCheckboxRow extends StatelessWidget {
  const _ProfileCheckboxRow({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final CaregiverChildOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String description = copy.caregiverChildAccessProfileDescription(
      _ageBandLabel(copy, option.ageBand),
      _languageLabel(copy, option.languageMode),
    );
    final String childLabel = _childLabel(
      option,
      copy.caregiverChildAccessUnnamedProfileLabel,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: ApSpacing.cardSmall / 2),
      child: DecoratedBox(
        key: ValueKey<String>(
          'caregiver-child-option-${option.childProfileId}',
        ),
        decoration: BoxDecoration(
          color: selected
              ? ApColorTokens.teal.withValues(alpha: 0.06)
              : ApColorTokens.surface,
          borderRadius: BorderRadius.circular(ApRadius.input),
          border: Border.all(
            color: selected ? ApColorTokens.teal : Colors.transparent,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(ApRadius.input),
          child: CheckboxListTile(
            value: selected,
            enabled: enabled,
            onChanged: enabled ? (bool? value) => onChanged?.call() : null,
            controlAffinity: ListTileControlAffinity.trailing,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: ApSpacing.cardSmall / 2,
            ),
            secondary: _ProfileAvatar(
              label: _initials(childLabel),
              selected: selected,
            ),
            title: Text(
              childLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: ApColorTokens.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              description,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.label,
    required this.selected,
    this.caregiver = false,
  });

  final String label;
  final bool selected;
  final bool caregiver;

  @override
  Widget build(BuildContext context) => Container(
    width: ApComponentTokens.buttonMinHeight,
    height: ApComponentTokens.buttonMinHeight,
    decoration: BoxDecoration(
      color: caregiver
          ? ApColorTokens.navy
          : selected
          ? ApColorTokens.teal.withValues(alpha: 0.08)
          : ApColorTokens.canvas,
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: caregiver
            ? ApColorTokens.surface
            : selected
            ? ApColorTokens.teal
            : ApColorTokens.navy,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

final class _ConfirmationSurface extends StatelessWidget {
  const _ConfirmationSurface({
    required this.snapshot,
    required this.selectedChildProfileIds,
    required this.caregiverLabel,
    required this.addedTitle,
    required this.removedTitle,
    required this.unchangedTitle,
    required this.noProfilesLabel,
  });

  final CaregiverChildAccessSnapshot snapshot;
  final Set<String> selectedChildProfileIds;
  final String caregiverLabel;
  final String addedTitle;
  final String removedTitle;
  final String unchangedTitle;
  final String noProfilesLabel;

  @override
  Widget build(BuildContext context) {
    final List<CaregiverChildOption> added = snapshot.childOptions
        .where(
          (CaregiverChildOption option) =>
              selectedChildProfileIds.contains(option.childProfileId) &&
              !snapshot.selectedChildProfileIds.contains(option.childProfileId),
        )
        .toList(growable: false);
    final List<CaregiverChildOption> removed = snapshot.childOptions
        .where(
          (CaregiverChildOption option) =>
              !selectedChildProfileIds.contains(option.childProfileId) &&
              snapshot.selectedChildProfileIds.contains(option.childProfileId),
        )
        .toList(growable: false);
    final List<CaregiverChildOption> unchanged = snapshot.childOptions
        .where(
          (CaregiverChildOption option) =>
              selectedChildProfileIds.contains(option.childProfileId) &&
              snapshot.selectedChildProfileIds.contains(option.childProfileId),
        )
        .toList(growable: false);
    return ApTrustIdentityFormSurface(
      padding: const EdgeInsets.all(ApSpacing.cardSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _CaregiverSummaryCard(
            caregiverLabel: caregiverLabel,
            caregiverName: snapshot.caregiverDisplayName,
            activeStatus: '',
          ),
          if (added.isNotEmpty) ...<Widget>[
            const SizedBox(height: ApSpacing.cardSmall),
            _ChangeGroup(
              icon: Icons.add_rounded,
              title: addedTitle,
              options: added,
            ),
          ],
          if (removed.isNotEmpty) ...<Widget>[
            const SizedBox(height: ApSpacing.cardSmall),
            _ChangeGroup(
              icon: Icons.lock_outline_rounded,
              title: removedTitle,
              options: removed,
            ),
          ],
          if (unchanged.isNotEmpty) ...<Widget>[
            const SizedBox(height: ApSpacing.cardSmall),
            _ChangeGroup(
              icon: Icons.check_rounded,
              title: unchangedTitle,
              options: unchanged,
            ),
          ],
          if (added.isEmpty && removed.isEmpty && unchanged.isEmpty)
            Text(noProfilesLabel),
        ],
      ),
    );
  }
}

final class _ChangeGroup extends StatelessWidget {
  const _ChangeGroup({
    required this.icon,
    required this.title,
    required this.options,
  });

  final IconData icon;
  final String title;
  final List<CaregiverChildOption> options;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.teal.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(ApRadius.input),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              icon,
              color: ApColorTokens.teal,
              size: ApComponentTokens.progressSize,
            ),
            const SizedBox(width: ApSpacing.cardSmall / 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: ApColorTokens.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: ApSpacing.cardSmall / 4),
                  for (final CaregiverChildOption option in options)
                    Text(
                      _childLabel(
                        option,
                        copy.caregiverChildAccessUnnamedProfileLabel,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ApColorTokens.softInk,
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
}

final class _AccessAssurance extends StatelessWidget {
  const _AccessAssurance({
    required this.visualState,
    required this.title,
    required this.message,
  });

  final _AccessVisualState visualState;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final Color tone = _toneFor(visualState);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: tone.withValues(alpha: 0.28)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApSpacing.cardSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width:
                      ApComponentTokens.progressSize +
                      (ApSpacing.cardSmall / 2),
                  height:
                      ApComponentTokens.progressSize +
                      (ApSpacing.cardSmall / 2),
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _assuranceIcon(visualState),
                    color: tone,
                    size: ApComponentTokens.progressSize,
                  ),
                ),
                const SizedBox(width: ApSpacing.cardSmall / 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: ApColorTokens.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: ApSpacing.cardSmall / 4),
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
}

final class _AccessActions extends StatelessWidget {
  const _AccessActions({
    required this.visualState,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final _AccessVisualState visualState;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      ApPrimaryButton(
        label: primaryLabel,
        loading: visualState == _AccessVisualState.loading,
        loadingSemanticLabel: primaryLabel,
        trailingIcon: _primaryIcon(visualState),
        onPressed: onPrimary,
      ),
      const SizedBox(height: ApSpacing.cardSmall / 2),
      ApTertiaryButton(label: secondaryLabel, onPressed: onSecondary),
    ],
  );
}

enum _AccessVisualState {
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
  confirmation,
  reducedMotion,
  largeText,
}

_AccessVisualState _resolveVisualState(
  BuildContext context,
  CaregiverChildAccessModel model,
) => switch (model.screenState) {
  ApScreenInitial<CaregiverChildAccessSnapshot>() ||
  ApScreenLoading<CaregiverChildAccessSnapshot>() => _AccessVisualState.loading,
  ApScreenEmpty<CaregiverChildAccessSnapshot>() => _AccessVisualState.empty,
  ApScreenRecoverableError<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.recoverable,
  ApScreenBlockingError<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.blocking,
  ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>() ||
  ApScreenOfflineWithoutCache<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.offline,
  ApScreenPermissionDenied<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.permissionDenied,
  ApScreenSessionExpired<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.sessionExpired,
  ApScreenReadOnly<CaregiverChildAccessSnapshot>() =>
    _AccessVisualState.readOnly,
  ApScreenContent<CaregiverChildAccessSnapshot>()
      when model.step == CaregiverChildAccessStep.success =>
    _AccessVisualState.success,
  ApScreenContent<CaregiverChildAccessSnapshot>()
      when model.step == CaregiverChildAccessStep.confirmation =>
    _AccessVisualState.confirmation,
  _ when MediaQuery.textScalerOf(context).scale(1) >= 1.7 =>
    _AccessVisualState.largeText,
  _ when MediaQuery.disableAnimationsOf(context) =>
    _AccessVisualState.reducedMotion,
  _ => _AccessVisualState.standard,
};

CaregiverChildAccessSnapshot? _visibleSnapshot(
  CaregiverChildAccessModel model,
) => switch (model.screenState) {
  ApScreenContent<CaregiverChildAccessSnapshot>(:final value) => value,
  ApScreenOfflineWithCache<CaregiverChildAccessSnapshot>(:final value) => value,
  ApScreenReadOnly<CaregiverChildAccessSnapshot>(value: final value) => value,
  ApScreenRecoverableError<CaregiverChildAccessSnapshot>() => model.snapshot,
  ApScreenEmpty<CaregiverChildAccessSnapshot>() => model.snapshot,
  _ => null,
};

final class _AccessCopy {
  const _AccessCopy({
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

_AccessCopy _accessCopy(
  AppLocalizations copy,
  _AccessVisualState state,
  CaregiverChildAccessSnapshot? snapshot,
  int selectedCount,
) {
  final String caregiverName = snapshot?.caregiverDisplayName ?? '';
  final int totalCount = snapshot?.childOptions.length ?? 0;
  final String selectionTitle = copy.caregiverChildAccessSelectionSummary(
    selectedCount,
    totalCount,
  );
  return switch (state) {
    _AccessVisualState.standard ||
    _AccessVisualState.reducedMotion ||
    _AccessVisualState.largeText => _AccessCopy(
      overline: copy.caregiverChildAccessDefaultOverline,
      title: copy.caregiverChildAccessDefaultTitle(caregiverName),
      message: copy.caregiverChildAccessDefaultMessage,
      assuranceTitle: selectionTitle,
      assuranceMessage: copy.caregiverChildAccessSelectionAssurance,
      primary: copy.caregiverChildAccessReviewAction,
      secondary: copy.caregiverChildAccessCancelAction,
    ),
    _AccessVisualState.loading => _AccessCopy(
      overline: copy.caregiverChildAccessLoadingOverline,
      title: copy.caregiverChildAccessLoadingTitle,
      message: copy.caregiverChildAccessLoadingMessage,
      assuranceTitle: copy.caregiverChildAccessLoadingTitle,
      assuranceMessage: copy.caregiverChildAccessLoadingMessage,
      primary: copy.caregiverChildAccessLoadingAction,
      secondary: copy.caregiverChildAccessCancelAction,
    ),
    _AccessVisualState.empty => _AccessCopy(
      overline: copy.caregiverChildAccessEmptyOverline,
      title: copy.caregiverChildAccessEmptyTitle,
      message: copy.caregiverChildAccessEmptyMessage,
      assuranceTitle: copy.caregiverChildAccessEmptyTitle,
      assuranceMessage: copy.caregiverChildAccessEmptyMessage,
      primary: copy.caregiverChildAccessCreateProfileAction,
      secondary: copy.caregiverChildAccessBackAction,
    ),
    _AccessVisualState.success => _AccessCopy(
      overline: copy.caregiverChildAccessSuccessOverline,
      title: copy.caregiverChildAccessSuccessTitle,
      message: copy.caregiverChildAccessSuccessMessage(
        caregiverName,
        selectedCount,
      ),
      assuranceTitle: selectionTitle,
      assuranceMessage: copy.caregiverChildAccessSavedAssurance,
      primary: copy.caregiverChildAccessDoneAction,
      secondary: copy.caregiverChildAccessReviewAgainAction,
    ),
    _AccessVisualState.recoverable => _AccessCopy(
      overline: copy.caregiverChildAccessRecoverableOverline,
      title: copy.caregiverChildAccessRecoverableTitle,
      message: copy.caregiverChildAccessRecoverableMessage,
      assuranceTitle: copy.caregiverChildAccessRecoverableTitle,
      assuranceMessage: copy.caregiverChildAccessRecoverableMessage,
      primary: copy.caregiverChildAccessReloadAction,
      secondary: copy.caregiverChildAccessBackAction,
    ),
    _AccessVisualState.blocking => _AccessCopy(
      overline: copy.caregiverChildAccessBlockingOverline,
      title: copy.caregiverChildAccessBlockingTitle,
      message: copy.caregiverChildAccessBlockingMessage,
      assuranceTitle: copy.caregiverChildAccessBlockingTitle,
      assuranceMessage: copy.caregiverChildAccessBlockingMessage,
      primary: copy.caregiverChildAccessBackAction,
      secondary: copy.caregiverChildAccessHelpAction,
    ),
    _AccessVisualState.offline => _AccessCopy(
      overline: copy.caregiverChildAccessOfflineOverline,
      title: copy.caregiverChildAccessOfflineTitle,
      message: copy.caregiverChildAccessOfflineMessage,
      assuranceTitle: selectionTitle,
      assuranceMessage: copy.caregiverChildAccessOfflineAssurance,
      primary: copy.caregiverChildAccessReconnectAction,
      secondary: copy.caregiverChildAccessBackAction,
    ),
    _AccessVisualState.permissionDenied => _AccessCopy(
      overline: copy.caregiverChildAccessDeniedOverline,
      title: copy.caregiverChildAccessDeniedTitle,
      message: copy.caregiverChildAccessDeniedMessage,
      assuranceTitle: copy.caregiverChildAccessDeniedTitle,
      assuranceMessage: copy.caregiverChildAccessDeniedMessage,
      primary: copy.caregiverChildAccessBackAction,
      secondary: copy.caregiverChildAccessHelpAction,
    ),
    _AccessVisualState.sessionExpired => _AccessCopy(
      overline: copy.caregiverChildAccessExpiredOverline,
      title: copy.caregiverChildAccessExpiredTitle,
      message: copy.caregiverChildAccessExpiredMessage,
      assuranceTitle: copy.caregiverChildAccessExpiredTitle,
      assuranceMessage: copy.caregiverChildAccessExpiredMessage,
      primary: copy.caregiverChildAccessSignInAction,
      secondary: copy.caregiverChildAccessBackAction,
    ),
    _AccessVisualState.readOnly => _AccessCopy(
      overline: copy.caregiverChildAccessReadOnlyOverline,
      title: copy.caregiverChildAccessReadOnlyTitle,
      message: copy.caregiverChildAccessReadOnlyMessage,
      assuranceTitle: selectionTitle,
      assuranceMessage: copy.caregiverChildAccessReadOnlyAssurance,
      primary: copy.caregiverChildAccessBackAction,
      secondary: copy.caregiverChildAccessHelpAction,
    ),
    _AccessVisualState.confirmation => _AccessCopy(
      overline: copy.caregiverChildAccessConfirmationOverline,
      title: copy.caregiverChildAccessConfirmationTitle(caregiverName),
      message: copy.caregiverChildAccessConfirmationMessage,
      assuranceTitle: selectionTitle,
      assuranceMessage: copy.caregiverChildAccessSelectionAssurance,
      primary: copy.caregiverChildAccessConfirmAction,
      secondary: copy.caregiverChildAccessEditAction,
    ),
  };
}

String _ageBandLabel(AppLocalizations copy, CaregiverChildAgeBand ageBand) =>
    switch (ageBand) {
      CaregiverChildAgeBand.zeroToFiveMonths =>
        copy.caregiverChildAccessAgeZeroToFiveMonths,
      CaregiverChildAgeBand.sixToElevenMonths =>
        copy.caregiverChildAccessAgeSixToElevenMonths,
      CaregiverChildAgeBand.twelveToSeventeenMonths =>
        copy.caregiverChildAccessAgeTwelveToSeventeenMonths,
      CaregiverChildAgeBand.eighteenToTwentyThreeMonths =>
        copy.caregiverChildAccessAgeEighteenToTwentyThreeMonths,
      CaregiverChildAgeBand.twentyFourToThirtyFiveMonths =>
        copy.caregiverChildAccessAgeTwentyFourToThirtyFiveMonths,
      CaregiverChildAgeBand.thirtySixToFortySevenMonths =>
        copy.caregiverChildAccessAgeThirtySixToFortySevenMonths,
      CaregiverChildAgeBand.fortyEightToFiftyNineMonths =>
        copy.caregiverChildAccessAgeFortyEightToFiftyNineMonths,
    };

String _languageLabel(AppLocalizations copy, CaregiverChildLanguageMode mode) =>
    switch (mode) {
      CaregiverChildLanguageMode.vietnamese =>
        copy.caregiverChildAccessLanguageVietnamese,
      CaregiverChildLanguageMode.bridgeVietnameseEnglish =>
        copy.caregiverChildAccessLanguageBridge,
      CaregiverChildLanguageMode.english =>
        copy.caregiverChildAccessLanguageEnglish,
    };

String _childLabel(CaregiverChildOption option, String unnamedProfileLabel) {
  final String? nickname = option.nickname?.trim();
  return nickname == null || nickname.isEmpty ? unnamedProfileLabel : nickname;
}

String _initials(String label) {
  final List<String> parts = label
      .trim()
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

Color _toneFor(_AccessVisualState state) => switch (state) {
  _AccessVisualState.recoverable ||
  _AccessVisualState.offline => ApColorTokens.orange,
  _AccessVisualState.blocking ||
  _AccessVisualState.permissionDenied => ApColorTokens.coral,
  _AccessVisualState.sessionExpired => ApColorTokens.blue,
  _ => ApColorTokens.teal,
};

IconData _assuranceIcon(_AccessVisualState state) => switch (state) {
  _AccessVisualState.recoverable ||
  _AccessVisualState.offline => Icons.schedule_rounded,
  _AccessVisualState.blocking ||
  _AccessVisualState.permissionDenied => Icons.shield_outlined,
  _AccessVisualState.sessionExpired => Icons.lock_clock_outlined,
  _AccessVisualState.success => Icons.verified_outlined,
  _ => Icons.check_rounded,
};

IconData _primaryIcon(_AccessVisualState state) => switch (state) {
  _AccessVisualState.recoverable ||
  _AccessVisualState.offline => Icons.refresh_rounded,
  _AccessVisualState.sessionExpired => Icons.login_rounded,
  _AccessVisualState.blocking ||
  _AccessVisualState.permissionDenied ||
  _AccessVisualState.readOnly => Icons.arrow_back_rounded,
  _AccessVisualState.empty => Icons.add_rounded,
  _AccessVisualState.success => Icons.check_rounded,
  _ => Icons.arrow_forward_rounded,
};
