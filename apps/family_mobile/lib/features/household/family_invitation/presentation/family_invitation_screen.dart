import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/family_invitation/application/family_invitation_controller.dart';
import 'package:family_mobile/features/household/family_invitation/domain/family_invitation.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class FamilyInvitationScreen extends ConsumerStatefulWidget {
  const FamilyInvitationScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    this.onCompleted,
    this.onInviteAnother,
    super.key,
  });

  final FamilyInvitationContext routeContext;
  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final ValueChanged<FamilyInvitationReceipt>? onCompleted;
  final VoidCallback? onInviteAnother;

  @override
  ConsumerState<FamilyInvitationScreen> createState() =>
      _FamilyInvitationScreenState();
}

final class _FamilyInvitationScreenState
    extends ConsumerState<FamilyInvitationScreen> {
  late final TextEditingController _recipientController;

  @override
  void initState() {
    super.initState();
    _recipientController = TextEditingController(
      text: widget.routeContext.initialRecipient,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(familyInvitationControllerProvider.notifier)
            .begin(widget.routeContext);
      }
    });
  }

  @override
  void didUpdateWidget(FamilyInvitationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext != widget.routeContext) {
      _recipientController.text = widget.routeContext.initialRecipient;
      ref
          .read(familyInvitationControllerProvider.notifier)
          .begin(widget.routeContext);
    }
  }

  @override
  void dispose() {
    _recipientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final FamilyInvitationModel model = ref.watch(
      familyInvitationControllerProvider,
    );
    final FamilyInvitationController controller = ref.read(
      familyInvitationControllerProvider.notifier,
    );
    final _FamilyInvitationVisualState visualState =
        _resolveFamilyInvitationVisualState(context, model);

    return FamilyInvitationView(
      model: model,
      recipientController: _recipientController,
      onBack: () {
        controller.begin(widget.routeContext);
        widget.onBack();
      },
      onHelp: widget.onHelp,
      onRecipientChanged: controller.updateRecipient,
      onRoleChanged: controller.updateRole,
      onChildChanged: controller.toggleChild,
      onPrimary: visualState == _FamilyInvitationVisualState.loading
          ? null
          : () async {
              switch (visualState) {
                case _FamilyInvitationVisualState.initial:
                case _FamilyInvitationVisualState.reducedMotion:
                case _FamilyInvitationVisualState.largeText:
                  if (model.step == FamilyInvitationStep.edit) {
                    controller.review();
                  } else {
                    await controller.submit();
                  }
                case _FamilyInvitationVisualState.success:
                  final ApScreenState<FamilyInvitationReceipt> screenState =
                      model.screenState;
                  if (screenState case ApScreenContent<FamilyInvitationReceipt>(
                    value: final FamilyInvitationReceipt receipt,
                  )) {
                    widget.onCompleted?.call(receipt);
                  }
                case _FamilyInvitationVisualState.recoverable:
                case _FamilyInvitationVisualState.offline:
                  await controller.retry();
                case _FamilyInvitationVisualState.blocking:
                case _FamilyInvitationVisualState.permissionDenied:
                  widget.onBack();
                case _FamilyInvitationVisualState.sessionExpired:
                  widget.onSignIn();
                case _FamilyInvitationVisualState.loading:
                  break;
              }
            },
      onSecondary: () {
        switch (visualState) {
          case _FamilyInvitationVisualState.initial:
          case _FamilyInvitationVisualState.reducedMotion:
          case _FamilyInvitationVisualState.largeText:
            if (model.step == FamilyInvitationStep.confirmation) {
              controller.edit();
            } else {
              controller.begin(widget.routeContext);
              widget.onBack();
            }
          case _FamilyInvitationVisualState.success:
            _recipientController.clear();
            controller.begin(
              FamilyInvitationContext(
                familyId: widget.routeContext.familyId,
                initialRecipient: '',
                initialRole: widget.routeContext.initialRole,
                childOptions: widget.routeContext.childOptions,
                initialChildProfileIds:
                    widget.routeContext.initialChildProfileIds,
                expiresInHours: widget.routeContext.expiresInHours,
                previewExpiresAtUtc: widget.routeContext.previewExpiresAtUtc,
                stepUpIntentId: widget.routeContext.stepUpIntentId,
              ),
            );
            widget.onInviteAnother?.call();
          case _FamilyInvitationVisualState.recoverable:
          case _FamilyInvitationVisualState.offline:
            controller.edit();
          case _FamilyInvitationVisualState.blocking:
          case _FamilyInvitationVisualState.permissionDenied:
            widget.onHelp();
          case _FamilyInvitationVisualState.sessionExpired:
            widget.onBack();
          case _FamilyInvitationVisualState.loading:
            break;
        }
      },
    );
  }
}

final class FamilyInvitationView extends StatelessWidget {
  const FamilyInvitationView({
    required this.model,
    required this.recipientController,
    required this.onBack,
    required this.onHelp,
    required this.onRecipientChanged,
    required this.onRoleChanged,
    required this.onChildChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final FamilyInvitationModel model;
  final TextEditingController recipientController;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final ValueChanged<String>? onRecipientChanged;
  final ValueChanged<FamilyInviteRole>? onRoleChanged;
  final ValueChanged<String>? onChildChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _FamilyInvitationVisualState visualState =
        _resolveFamilyInvitationVisualState(context, model);
    final _FamilyInvitationCopy visualCopy = _familyInvitationCopy(
      copy,
      visualState,
      model,
    );
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustHouseholdHeader(
            backSemanticLabel: copy.familyInvitationBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.familyInvitationHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          _InvitationProgress(
            step: model.step,
            semanticLabel: copy.familyInvitationProgressLabel,
            informationLabel: copy.familyInvitationProgressInformation,
            reviewLabel: copy.familyInvitationProgressReview,
            nextLabel: copy.familyInvitationProgressNext,
            finalLabel: copy.familyInvitationProgressFinal,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApStateView<FamilyInvitationReceipt>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<FamilyInvitationReceipt> state,
                ) => ApStateTransition(
                  duration: ApMotionTokens.component,
                  child: _FamilyInvitationBody(
                    key: ValueKey<String>(
                      '${visualState.name}-${model.step.name}',
                    ),
                    model: model,
                    visualState: visualState,
                    copy: visualCopy,
                    recipientController: recipientController,
                    stageLabel: copy.familyInvitationStageLabel,
                    fieldSummaryLabel: copy.familyInvitationFieldSummaryLabel,
                    emailLabel: copy.familyInvitationEmailLabel,
                    emailHelper: copy.familyInvitationEmailHelper,
                    emailError: _fieldError(copy, model.fieldIssue),
                    participationLabel: copy.familyInvitationParticipationLabel,
                    caregiverRole: copy.familyInvitationCaregiverRole,
                    caregiverHelp: copy.familyInvitationCaregiverHelp,
                    adminRole: copy.familyInvitationAdminRole,
                    adminHelp: copy.familyInvitationAdminHelp,
                    accessTitle: copy.familyInvitationAccessTitle,
                    accessHelper: copy.familyInvitationAccessHelper,
                    noChildAccess: copy.familyInvitationNoChildAccess,
                    contentTitle: copy.familyInvitationContentTitle,
                    contentValue: copy.familyInvitationContentValue,
                    expiryLabel: copy.familyInvitationExpiryLabel,
                    expiryHelper: copy.familyInvitationExpiryHelper,
                    recipientNotAuthorizedTitle:
                        copy.familyInvitationRecipientNotAuthorizedTitle,
                    recipientNotAuthorizedMessage:
                        copy.familyInvitationRecipientNotAuthorizedMessage,
                    deliveryBoundary: copy.familyInvitationDeliveryBoundary,
                    onRecipientChanged: onRecipientChanged,
                    onRoleChanged: onRoleChanged,
                    onChildChanged: onChildChanged,
                    onPrimary: onPrimary,
                    onSecondary: onSecondary,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

final class _FamilyInvitationBody extends StatelessWidget {
  const _FamilyInvitationBody({
    required this.model,
    required this.visualState,
    required this.copy,
    required this.recipientController,
    required this.stageLabel,
    required this.fieldSummaryLabel,
    required this.emailLabel,
    required this.emailHelper,
    required this.emailError,
    required this.participationLabel,
    required this.caregiverRole,
    required this.caregiverHelp,
    required this.adminRole,
    required this.adminHelp,
    required this.accessTitle,
    required this.accessHelper,
    required this.noChildAccess,
    required this.contentTitle,
    required this.contentValue,
    required this.expiryLabel,
    required this.expiryHelper,
    required this.recipientNotAuthorizedTitle,
    required this.recipientNotAuthorizedMessage,
    required this.deliveryBoundary,
    required this.onRecipientChanged,
    required this.onRoleChanged,
    required this.onChildChanged,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final FamilyInvitationModel model;
  final _FamilyInvitationVisualState visualState;
  final _FamilyInvitationCopy copy;
  final TextEditingController recipientController;
  final String stageLabel;
  final String fieldSummaryLabel;
  final String emailLabel;
  final String emailHelper;
  final String? emailError;
  final String participationLabel;
  final String caregiverRole;
  final String caregiverHelp;
  final String adminRole;
  final String adminHelp;
  final String accessTitle;
  final String accessHelper;
  final String noChildAccess;
  final String contentTitle;
  final String contentValue;
  final String expiryLabel;
  final String expiryHelper;
  final String recipientNotAuthorizedTitle;
  final String recipientNotAuthorizedMessage;
  final String deliveryBoundary;
  final ValueChanged<String>? onRecipientChanged;
  final ValueChanged<FamilyInviteRole>? onRoleChanged;
  final ValueChanged<String>? onChildChanged;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  bool get _isEditable =>
      model.step == FamilyInvitationStep.edit &&
      (visualState == _FamilyInvitationVisualState.initial ||
          visualState == _FamilyInvitationVisualState.reducedMotion ||
          visualState == _FamilyInvitationVisualState.largeText);

  bool get _showDraft => switch (visualState) {
    _FamilyInvitationVisualState.blocking ||
    _FamilyInvitationVisualState.permissionDenied ||
    _FamilyInvitationVisualState.sessionExpired => false,
    _ => true,
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final bool wide =
          constraints.maxWidth >= ApBreakpoints.medium &&
          MediaQuery.sizeOf(context).height < 960 &&
          !largeText;
      final Widget introduction = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!largeText)
            _InvitationStage(
              semanticLabel: stageLabel,
              tone: _toneFor(visualState),
              reducedMotion: MediaQuery.disableAnimationsOf(context),
            ),
          if (!largeText) const SizedBox(height: ApSpacing.cardSmall),
          _InvitationHeading(copy: copy),
        ],
      );
      final Widget decision = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (_showDraft)
            _InvitationDetails(
              model: model,
              editable: _isEditable,
              recipientController: recipientController,
              fieldSummaryLabel: fieldSummaryLabel,
              emailLabel: emailLabel,
              emailHelper: emailHelper,
              emailError: emailError,
              participationLabel: participationLabel,
              caregiverRole: caregiverRole,
              caregiverHelp: caregiverHelp,
              adminRole: adminRole,
              adminHelp: adminHelp,
              accessTitle: accessTitle,
              accessHelper: accessHelper,
              noChildAccess: noChildAccess,
              contentTitle: contentTitle,
              contentValue: contentValue,
              expiryLabel: expiryLabel,
              expiryHelper: expiryHelper,
              onRecipientChanged: onRecipientChanged,
              onRoleChanged: onRoleChanged,
              onChildChanged: onChildChanged,
            ),
          const SizedBox(height: ApSpacing.cardSmall),
          _InvitationAssurance(
            icon: visualState == _FamilyInvitationVisualState.success
                ? Icons.mark_email_read_outlined
                : Icons.shield_outlined,
            title: visualState == _FamilyInvitationVisualState.success
                ? recipientNotAuthorizedTitle
                : copy.assuranceTitle,
            message: visualState == _FamilyInvitationVisualState.success
                ? '$recipientNotAuthorizedMessage $deliveryBoundary'
                : copy.assuranceMessage,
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
                  label: copy.primary,
                  loading: visualState == _FamilyInvitationVisualState.loading,
                  loadingSemanticLabel: copy.primary,
                  trailingIcon:
                      visualState == _FamilyInvitationVisualState.loading
                      ? null
                      : _primaryIcon(visualState, model.step),
                  onPressed: onPrimary,
                ),
                const SizedBox(height: ApSpacing.ctaGap),
                ApTertiaryButton(label: copy.secondary, onPressed: onSecondary),
                Text(
                  copy.footnote,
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

      if (wide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: introduction),
            const SizedBox(width: ApSpacing.groupLarge),
            Expanded(child: decision),
          ],
        );
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          introduction,
          const SizedBox(height: ApSpacing.cardSmall),
          decision,
        ],
      );
    },
  );
}

final class _InvitationProgress extends StatelessWidget {
  const _InvitationProgress({
    required this.step,
    required this.semanticLabel,
    required this.informationLabel,
    required this.reviewLabel,
    required this.nextLabel,
    required this.finalLabel,
  });

  final FamilyInvitationStep step;
  final String semanticLabel;
  final String informationLabel;
  final String reviewLabel;
  final String nextLabel;
  final String finalLabel;

  @override
  Widget build(BuildContext context) {
    final bool confirmation = step == FamilyInvitationStep.confirmation;
    return Semantics(
      container: true,
      label:
          '$semanticLabel. ${confirmation ? reviewLabel : informationLabel}. '
          '${confirmation ? finalLabel : nextLabel}',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ApLayoutTokens.readableMaxWidth,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _ProgressStep(
                  label: informationLabel,
                  index: '1',
                  active: !confirmation,
                  complete: confirmation,
                ),
              ),
              SizedBox(
                width: ApSpacing.groupLarge,
                child: Divider(
                  height: ApComponentTokens.noticeBorderWidth,
                  color: ApColorTokens.teal.withValues(alpha: 0.35),
                ),
              ),
              Expanded(
                child: _ProgressStep(
                  label: reviewLabel,
                  index: '2',
                  active: confirmation,
                  complete: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.label,
    required this.index,
    required this.active,
    required this.complete,
  });

  final String label;
  final String index;
  final bool active;
  final bool complete;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      DecoratedBox(
        decoration: BoxDecoration(
          color: active || complete
              ? ApColorTokens.teal
              : ApColorTokens.surface,
          shape: BoxShape.circle,
          border: Border.all(color: ApColorTokens.teal),
        ),
        child: SizedBox.square(
          dimension: ApComponentTokens.progressSize * 2,
          child: Center(
            child: complete
                ? Icon(
                    Icons.check_rounded,
                    size: ApComponentTokens.progressSize,
                    color: ApColorTokens.surface,
                  )
                : Text(
                    index,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: active
                          ? ApColorTokens.surface
                          : ApColorTokens.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
      const SizedBox(height: ApSpacing.cardSmall / 4),
      Text(
        active ? '$index · $label' : label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: active ? ApColorTokens.navy : ApColorTokens.softInk,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    ],
  );
}

final class _InvitationStage extends StatelessWidget {
  const _InvitationStage({
    required this.semanticLabel,
    required this.tone,
    required this.reducedMotion,
  });

  final String semanticLabel;
  final Color tone;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: SizedBox(
        height: ApComponentTokens.stateIconSize * 2.25,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: ApComponentTokens.stateIconSize * 2.25,
              height: ApComponentTokens.stateIconSize,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(ApRadius.stage),
                border: Border.all(color: tone.withValues(alpha: 0.24)),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _StageNode(icon: Icons.home_rounded, color: ApColorTokens.navy),
                SizedBox(
                  width: ApSpacing.groupLarge,
                  child: Divider(
                    color: tone,
                    thickness: ApComponentTokens.noticeBorderWidth,
                  ),
                ),
                _StageNode(icon: Icons.person_add_alt_1_rounded, color: tone),
              ],
            ),
            if (!reducedMotion)
              Positioned(
                top: ApSpacing.cardSmall / 2,
                right: ApSpacing.groupLarge,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: ApColorTokens.orange,
                  size: ApComponentTokens.progressSize,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

final class _StageNode extends StatelessWidget {
  const _StageNode({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.surface,
      shape: BoxShape.circle,
      border: Border.all(color: color),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.ink.withValues(alpha: 0.08),
          blurRadius: ApSpacing.cardSmall,
          offset: Offset(0, ApSpacing.cardSmall / 2),
        ),
      ],
    ),
    child: SizedBox.square(
      dimension: ApComponentTokens.stateIconSize,
      child: Icon(icon, color: color),
    ),
  );
}

final class _InvitationHeading extends StatelessWidget {
  const _InvitationHeading({required this.copy});

  final _FamilyInvitationCopy copy;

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
              letterSpacing: 1.4,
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

final class _InvitationDetails extends StatelessWidget {
  const _InvitationDetails({
    required this.model,
    required this.editable,
    required this.recipientController,
    required this.fieldSummaryLabel,
    required this.emailLabel,
    required this.emailHelper,
    required this.emailError,
    required this.participationLabel,
    required this.caregiverRole,
    required this.caregiverHelp,
    required this.adminRole,
    required this.adminHelp,
    required this.accessTitle,
    required this.accessHelper,
    required this.noChildAccess,
    required this.contentTitle,
    required this.contentValue,
    required this.expiryLabel,
    required this.expiryHelper,
    required this.onRecipientChanged,
    required this.onRoleChanged,
    required this.onChildChanged,
  });

  final FamilyInvitationModel model;
  final bool editable;
  final TextEditingController recipientController;
  final String fieldSummaryLabel;
  final String emailLabel;
  final String emailHelper;
  final String? emailError;
  final String participationLabel;
  final String caregiverRole;
  final String caregiverHelp;
  final String adminRole;
  final String adminHelp;
  final String accessTitle;
  final String accessHelper;
  final String noChildAccess;
  final String contentTitle;
  final String contentValue;
  final String expiryLabel;
  final String expiryHelper;
  final ValueChanged<String>? onRecipientChanged;
  final ValueChanged<FamilyInviteRole>? onRoleChanged;
  final ValueChanged<String>? onChildChanged;

  @override
  Widget build(BuildContext context) {
    final FamilyInvitationDraft? draft = model.draft;
    final FamilyInvitationContext? routeContext = model.context;
    if (draft == null || routeContext == null) {
      return const SizedBox.shrink();
    }
    final bool confirmation = model.step == FamilyInvitationStep.confirmation;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Semantics(
          container: true,
          label: confirmation ? fieldSummaryLabel : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (confirmation)
                _SummaryRow(
                  icon: Icons.mail_outline_rounded,
                  label: emailLabel,
                  value: maskInvitationRecipient(draft.recipient),
                )
              else
                ApTextField(
                  key: const ValueKey<String>('family-invitation-email'),
                  label: emailLabel,
                  controller: recipientController,
                  enabled: editable,
                  helperText: emailHelper,
                  errorText: emailError,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.email],
                  maxLength: 320,
                  prefixIcon: const Icon(Icons.mail_outline_rounded),
                  onChanged: onRecipientChanged,
                ),
              const SizedBox(height: ApSpacing.cardSmall),
              if (confirmation)
                _SummaryRow(
                  icon: Icons.badge_outlined,
                  label: participationLabel,
                  value: draft.role == FamilyInviteRole.caregiver
                      ? caregiverRole
                      : adminRole,
                )
              else ...<Widget>[
                Text(
                  participationLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: ApColorTokens.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: ApSpacing.cardSmall / 2),
                _InvitationRoleSelector(
                  label: participationLabel,
                  value: draft.role,
                  caregiverLabel: caregiverRole,
                  adminLabel: adminRole,
                  onChanged: editable ? onRoleChanged : null,
                ),
                Text(
                  draft.role == FamilyInviteRole.caregiver
                      ? caregiverHelp
                      : adminHelp,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
                ),
              ],
              const SizedBox(height: ApSpacing.cardSmall),
              Text(
                accessTitle,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: ApColorTokens.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                accessHelper,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
              const SizedBox(height: ApSpacing.cardSmall / 2),
              if (draft.role == FamilyInviteRole.familyAdmin)
                _SummaryRow(
                  icon: Icons.family_restroom_rounded,
                  label: participationLabel,
                  value: adminHelp,
                )
              else if (routeContext.childOptions.isEmpty)
                _SummaryRow(
                  icon: Icons.person_off_outlined,
                  label: accessTitle,
                  value: noChildAccess,
                )
              else
                for (final FamilyInviteChildOption child
                    in routeContext.childOptions)
                  if (confirmation && draft.childProfileIds.contains(child.id))
                    _SummaryRow(
                      icon: Icons.child_care_rounded,
                      label: accessTitle,
                      value: child.label,
                    )
                  else if (!confirmation)
                    ApCheckbox(
                      label: child.label,
                      value: draft.childProfileIds.contains(child.id),
                      onChanged: editable
                          ? (bool? _) => onChildChanged?.call(child.id)
                          : null,
                    ),
              if (draft.role == FamilyInviteRole.caregiver &&
                  draft.childProfileIds.isEmpty)
                _SummaryRow(
                  icon: Icons.visibility_off_outlined,
                  label: accessTitle,
                  value: noChildAccess,
                ),
              const SizedBox(height: ApSpacing.cardSmall / 2),
              _SummaryRow(
                icon: Icons.auto_stories_outlined,
                label: contentTitle,
                value: contentValue,
              ),
              const SizedBox(height: ApSpacing.cardSmall / 2),
              _SummaryRow(
                icon: Icons.schedule_rounded,
                label: expiryLabel,
                value: _formatExpiry(context, draft.previewExpiresAtUtc),
                helper: expiryHelper,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _InvitationRoleSelector extends StatelessWidget {
  const _InvitationRoleSelector({
    required this.label,
    required this.value,
    required this.caregiverLabel,
    required this.adminLabel,
    required this.onChanged,
  });

  final String label;
  final FamilyInviteRole value;
  final String caregiverLabel;
  final String adminLabel;
  final ValueChanged<FamilyInviteRole>? onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final List<ApRadioOption<FamilyInviteRole>> options =
          <ApRadioOption<FamilyInviteRole>>[
            ApRadioOption<FamilyInviteRole>(
              value: FamilyInviteRole.caregiver,
              label: caregiverLabel,
            ),
            ApRadioOption<FamilyInviteRole>(
              value: FamilyInviteRole.familyAdmin,
              label: adminLabel,
            ),
          ];
      if (MediaQuery.textScalerOf(context).scale(1) < 1.7 &&
          constraints.maxWidth >= 280) {
        return ApRadioGroup<FamilyInviteRole>(
          label: label,
          value: value,
          options: options,
          onChanged: onChanged,
        );
      }
      return Semantics(
        container: true,
        label: label,
        child: RadioGroup<FamilyInviteRole>(
          groupValue: value,
          onChanged: (FamilyInviteRole? next) {
            if (next != null) {
              onChanged?.call(next);
            }
          },
          child: Column(
            children: <Widget>[
              for (final ApRadioOption<FamilyInviteRole> option in options)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: ApSpacing.cardSmall / 2,
                  ),
                  child: Material(
                    color: option.value == value
                        ? ApColorTokens.teal.withValues(alpha: 0.08)
                        : ApColorTokens.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(ApRadius.input),
                      side: BorderSide(
                        color: option.value == value
                            ? ApColorTokens.teal
                            : ApColorTokens.border,
                      ),
                    ),
                    child: RadioListTile<FamilyInviteRole>(
                      value: option.value,
                      title: Text(option.label),
                      enabled: onChanged != null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: ApSpacing.cardSmall / 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

final class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.helper,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? helper;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ApSpacing.cardSmall / 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: ApColorTokens.teal),
        const SizedBox(width: ApSpacing.cardSmall / 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: ApColorTokens.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (helper case final String value)
                Text(
                  value,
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

final class _InvitationAssurance extends StatelessWidget {
  const _InvitationAssurance({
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

enum _FamilyInvitationVisualState {
  initial,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  permissionDenied,
  sessionExpired,
  reducedMotion,
  largeText,
}

_FamilyInvitationVisualState _resolveFamilyInvitationVisualState(
  BuildContext context,
  FamilyInvitationModel model,
) => switch (model.screenState) {
  ApScreenLoading<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.loading,
  ApScreenContent<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.success,
  ApScreenRecoverableError<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.recoverable,
  ApScreenBlockingError<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.blocking,
  ApScreenOfflineWithoutCache<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.offline,
  ApScreenPermissionDenied<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.permissionDenied,
  ApScreenSessionExpired<FamilyInvitationReceipt>() =>
    _FamilyInvitationVisualState.sessionExpired,
  _ when MediaQuery.textScalerOf(context).scale(1) >= 1.7 =>
    _FamilyInvitationVisualState.largeText,
  _ when MediaQuery.disableAnimationsOf(context) =>
    _FamilyInvitationVisualState.reducedMotion,
  _ => _FamilyInvitationVisualState.initial,
};

final class _FamilyInvitationCopy {
  const _FamilyInvitationCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.assuranceTitle,
    required this.assuranceMessage,
    required this.primary,
    required this.secondary,
    required this.footnote,
  });

  final String overline;
  final String title;
  final String message;
  final String assuranceTitle;
  final String assuranceMessage;
  final String primary;
  final String secondary;
  final String footnote;
}

_FamilyInvitationCopy _familyInvitationCopy(
  AppLocalizations copy,
  _FamilyInvitationVisualState state,
  FamilyInvitationModel model,
) {
  final bool confirmation = model.step == FamilyInvitationStep.confirmation;
  return switch (state) {
    _FamilyInvitationVisualState.initial ||
    _FamilyInvitationVisualState.reducedMotion ||
    _FamilyInvitationVisualState.largeText => _FamilyInvitationCopy(
      overline: confirmation
          ? copy.familyInvitationConfirmationOverline
          : copy.familyInvitationDefaultOverline,
      title: confirmation
          ? copy.familyInvitationConfirmationTitle
          : copy.familyInvitationDefaultTitle,
      message: confirmation
          ? copy.familyInvitationConfirmationMessage
          : copy.familyInvitationDefaultMessage,
      assuranceTitle: copy.familyInvitationRecipientNotAuthorizedTitle,
      assuranceMessage: copy.familyInvitationRecipientNotAuthorizedMessage,
      primary: confirmation
          ? copy.familyInvitationConfirmAction
          : copy.familyInvitationReviewAction,
      secondary: confirmation
          ? copy.familyInvitationEditAction
          : copy.familyInvitationCancelAction,
      footnote: confirmation
          ? copy.familyInvitationProgressFinal
          : copy.familyInvitationProgressNext,
    ),
    _FamilyInvitationVisualState.loading => _FamilyInvitationCopy(
      overline: copy.familyInvitationLoadingOverline,
      title: copy.familyInvitationLoadingTitle,
      message: copy.familyInvitationLoadingMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationCreatingAction,
      secondary: copy.familyInvitationEditAction,
      footnote: copy.familyInvitationLoadingMessage,
    ),
    _FamilyInvitationVisualState.success => _FamilyInvitationCopy(
      overline: copy.familyInvitationSuccessOverline,
      title: copy.familyInvitationSuccessTitle,
      message: copy.familyInvitationSuccessMessage,
      assuranceTitle: copy.familyInvitationRecipientNotAuthorizedTitle,
      assuranceMessage: copy.familyInvitationRecipientNotAuthorizedMessage,
      primary: copy.familyInvitationMemberListAction,
      secondary: copy.familyInvitationInviteAnotherAction,
      footnote: copy.familyInvitationDeliveryBoundary,
    ),
    _FamilyInvitationVisualState.recoverable => _FamilyInvitationCopy(
      overline: copy.familyInvitationRecoverableOverline,
      title: copy.familyInvitationRecoverableTitle,
      message: copy.familyInvitationRecoverableMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationRetryAction,
      secondary: copy.familyInvitationEditAction,
      footnote: copy.familyInvitationNotChangedMessage,
    ),
    _FamilyInvitationVisualState.blocking => _FamilyInvitationCopy(
      overline: copy.familyInvitationBlockingOverline,
      title: model.failureReason == FamilyInvitationFailureReason.memberLimit
          ? copy.familyInvitationLimitTitle
          : copy.familyInvitationBlockingTitle,
      message: model.failureReason == FamilyInvitationFailureReason.memberLimit
          ? copy.familyInvitationLimitMessage
          : copy.familyInvitationBlockingMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationBackAction,
      secondary: copy.familyInvitationHelpAction,
      footnote: copy.familyInvitationNotChangedMessage,
    ),
    _FamilyInvitationVisualState.offline => _FamilyInvitationCopy(
      overline: copy.familyInvitationOfflineOverline,
      title: copy.familyInvitationOfflineTitle,
      message: copy.familyInvitationOfflineMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationRetryAction,
      secondary: copy.familyInvitationEditAction,
      footnote: copy.familyInvitationNotChangedMessage,
    ),
    _FamilyInvitationVisualState.permissionDenied => _FamilyInvitationCopy(
      overline: copy.familyInvitationDeniedOverline,
      title: copy.familyInvitationDeniedTitle,
      message: copy.familyInvitationDeniedMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationBackAction,
      secondary: copy.familyInvitationHelpAction,
      footnote: copy.familyInvitationNotChangedMessage,
    ),
    _FamilyInvitationVisualState.sessionExpired => _FamilyInvitationCopy(
      overline: copy.familyInvitationExpiredOverline,
      title: copy.familyInvitationExpiredTitle,
      message: copy.familyInvitationExpiredMessage,
      assuranceTitle: copy.familyInvitationNotChangedTitle,
      assuranceMessage: copy.familyInvitationNotChangedMessage,
      primary: copy.familyInvitationSignInAction,
      secondary: copy.familyInvitationBackAction,
      footnote: copy.familyInvitationNotChangedMessage,
    ),
  };
}

String? _fieldError(AppLocalizations copy, FamilyInvitationFieldIssue? issue) =>
    switch (issue) {
      FamilyInvitationFieldIssue.recipientRequired =>
        copy.familyInvitationEmailRequired,
      FamilyInvitationFieldIssue.recipientInvalid =>
        copy.familyInvitationEmailInvalid,
      FamilyInvitationFieldIssue.recipientTooLong =>
        copy.familyInvitationEmailTooLong,
      FamilyInvitationFieldIssue.expiryInvalid ||
      FamilyInvitationFieldIssue.childScopeInvalid =>
        copy.familyInvitationBlockingMessage,
      null => null,
    };

Color _toneFor(_FamilyInvitationVisualState state) => switch (state) {
  _FamilyInvitationVisualState.recoverable ||
  _FamilyInvitationVisualState.offline => ApColorTokens.orange,
  _FamilyInvitationVisualState.blocking ||
  _FamilyInvitationVisualState.permissionDenied => ApColorTokens.coral,
  _FamilyInvitationVisualState.sessionExpired => ApColorTokens.blue,
  _ => ApColorTokens.teal,
};

IconData _primaryIcon(
  _FamilyInvitationVisualState state,
  FamilyInvitationStep step,
) => switch (state) {
  _FamilyInvitationVisualState.success => Icons.group_outlined,
  _FamilyInvitationVisualState.recoverable ||
  _FamilyInvitationVisualState.offline => Icons.refresh_rounded,
  _FamilyInvitationVisualState.sessionExpired => Icons.login_rounded,
  _ when step == FamilyInvitationStep.confirmation => Icons.send_outlined,
  _ => Icons.arrow_forward_rounded,
};

String _formatExpiry(BuildContext context, DateTime utc) {
  final DateTime local = utc.toLocal();
  final MaterialLocalizations localizations = MaterialLocalizations.of(context);
  return '${localizations.formatMediumDate(local)}, '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}
