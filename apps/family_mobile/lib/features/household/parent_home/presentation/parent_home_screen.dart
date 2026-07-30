import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/domain/child_profile_fields.dart';
import 'package:family_mobile/features/household/parent_home/application/parent_home_controller.dart';
import 'package:family_mobile/features/household/parent_home/domain/parent_home.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ParentHomeSnapshotAction = void Function(ParentHomeSnapshot snapshot);
typedef ParentHomeChildAction =
    void Function(ParentHomeSnapshot snapshot, ParentHomeChildSummary child);

final class ParentHomeScreen extends ConsumerStatefulWidget {
  const ParentHomeScreen({
    required this.onHelp,
    required this.onCreateHousehold,
    required this.onCreateChildProfile,
    required this.onOpenChildProfile,
    required this.onOpenFamily,
    required this.onOpenSecurity,
    required this.onOpenSettings,
    required this.onSignIn,
    super.key,
  });

  final VoidCallback onHelp;
  final VoidCallback onCreateHousehold;
  final ParentHomeSnapshotAction onCreateChildProfile;
  final ParentHomeChildAction onOpenChildProfile;
  final ParentHomeSnapshotAction onOpenFamily;
  final ParentHomeSnapshotAction onOpenSecurity;
  final ParentHomeSnapshotAction onOpenSettings;
  final VoidCallback onSignIn;

  @override
  ConsumerState<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

final class _ParentHomeScreenState extends ConsumerState<ParentHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(parentHomeControllerProvider.notifier).load());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ApScreenState<ParentHomeSnapshot> state = ref.watch(
      parentHomeControllerProvider,
    );
    return ParentHomeView(
      state: state,
      onHelp: widget.onHelp,
      onCreateHousehold: widget.onCreateHousehold,
      onCreateChildProfile: widget.onCreateChildProfile,
      onOpenChildProfile: widget.onOpenChildProfile,
      onOpenFamily: widget.onOpenFamily,
      onOpenSecurity: widget.onOpenSecurity,
      onOpenSettings: widget.onOpenSettings,
      onSignIn: widget.onSignIn,
      onRetry: () => ref.read(parentHomeControllerProvider.notifier).retry(),
    );
  }
}

final class ParentHomeView extends StatelessWidget {
  const ParentHomeView({
    required this.state,
    required this.onHelp,
    required this.onCreateHousehold,
    required this.onCreateChildProfile,
    required this.onOpenChildProfile,
    required this.onOpenFamily,
    required this.onOpenSecurity,
    required this.onOpenSettings,
    required this.onSignIn,
    required this.onRetry,
    super.key,
  });

  final ApScreenState<ParentHomeSnapshot> state;
  final VoidCallback? onHelp;
  final VoidCallback? onCreateHousehold;
  final ParentHomeSnapshotAction? onCreateChildProfile;
  final ParentHomeChildAction? onOpenChildProfile;
  final ParentHomeSnapshotAction? onOpenFamily;
  final ParentHomeSnapshotAction? onOpenSecurity;
  final ParentHomeSnapshotAction? onOpenSettings;
  final VoidCallback? onSignIn;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApParentHomeShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApParentHomeHeader(
            logoSemanticLabel: copy.parentHomeLogoLabel,
            helpLabel: copy.parentHomeHelpAction,
            onHelp: onHelp,
          ),
          SizedBox(height: ApSpacing.groupLarge),
          ApStateTransition(
            duration: ApMotionTokens.component,
            child: _ParentHomeStateBody(
              key: ValueKey<Type>(state.runtimeType),
              state: state,
              onCreateHousehold: onCreateHousehold,
              onCreateChildProfile: onCreateChildProfile,
              onOpenChildProfile: onOpenChildProfile,
              onOpenFamily: onOpenFamily,
              onOpenSecurity: onOpenSecurity,
              onOpenSettings: onOpenSettings,
              onSignIn: onSignIn,
              onRetry: onRetry,
            ),
          ),
        ],
      ),
    );
  }
}

final class _ParentHomeStateBody extends StatelessWidget {
  const _ParentHomeStateBody({
    required this.state,
    required this.onCreateHousehold,
    required this.onCreateChildProfile,
    required this.onOpenChildProfile,
    required this.onOpenFamily,
    required this.onOpenSecurity,
    required this.onOpenSettings,
    required this.onSignIn,
    required this.onRetry,
    super.key,
  });

  final ApScreenState<ParentHomeSnapshot> state;
  final VoidCallback? onCreateHousehold;
  final ParentHomeSnapshotAction? onCreateChildProfile;
  final ParentHomeChildAction? onOpenChildProfile;
  final ParentHomeSnapshotAction? onOpenFamily;
  final ParentHomeSnapshotAction? onOpenSecurity;
  final ParentHomeSnapshotAction? onOpenSettings;
  final VoidCallback? onSignIn;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return switch (state) {
      ApScreenContent<ParentHomeSnapshot>(:final value) => _ParentHomeContent(
        snapshot: value,
        onCreateChildProfile: onCreateChildProfile,
        onOpenChildProfile: onOpenChildProfile,
        onOpenFamily: onOpenFamily,
        onOpenSecurity: onOpenSecurity,
        onOpenSettings: onOpenSettings,
      ),
      ApScreenOfflineWithCache<ParentHomeSnapshot>(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApOfflineBanner(
            message: copy.parentHomeOfflineWithCache,
            semanticLabel: copy.parentHomeOfflineWithCache,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          _ParentHomeContent(
            snapshot: value,
            onCreateChildProfile: null,
            onOpenChildProfile: onOpenChildProfile,
            onOpenFamily: onOpenFamily,
            onOpenSecurity: null,
            onOpenSettings: null,
          ),
        ],
      ),
      ApScreenInitial<ParentHomeSnapshot>() ||
      ApScreenLoading<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApLoadingState(semanticLabel: copy.parentHomeLoadingLabel),
      ),
      ApScreenEmpty<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApEmptyState(
          title: copy.parentHomeEmptyTitle,
          message: copy.parentHomeEmptyMessage,
          semanticLabel:
              '${copy.parentHomeEmptyTitle}. ${copy.parentHomeEmptyMessage}',
          action: ApPrimaryButton(
            label: copy.parentHomeCreateHouseholdAction,
            onPressed: onCreateHousehold,
          ),
        ),
      ),
      ApScreenOfflineWithoutCache<ParentHomeSnapshot>() =>
        _ParentHomeStatusLayout(
          child: ApOfflineState(
            title: copy.parentHomeOfflineTitle,
            message: copy.parentHomeOfflineMessage,
            semanticLabel:
                '${copy.parentHomeOfflineTitle}. '
                '${copy.parentHomeOfflineMessage}',
            action: ApPrimaryButton(
              label: copy.parentHomeRetryAction,
              onPressed: onRetry,
            ),
          ),
        ),
      ApScreenRecoverableError<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApRecoverableErrorState(
          title: copy.parentHomeRecoverableTitle,
          message: copy.parentHomeRecoverableMessage,
          semanticLabel:
              '${copy.parentHomeRecoverableTitle}. '
              '${copy.parentHomeRecoverableMessage}',
          action: ApPrimaryButton(
            label: copy.parentHomeRetryAction,
            onPressed: onRetry,
          ),
        ),
      ),
      ApScreenBlockingError<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApBlockingErrorState(
          title: copy.parentHomeBlockingTitle,
          message: copy.parentHomeBlockingMessage,
          semanticLabel:
              '${copy.parentHomeBlockingTitle}. '
              '${copy.parentHomeBlockingMessage}',
        ),
      ),
      ApScreenPermissionRequired<ParentHomeSnapshot>() ||
      ApScreenPermissionDenied<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApPermissionState(
          title: copy.parentHomeDeniedTitle,
          message: copy.parentHomeDeniedMessage,
          semanticLabel:
              '${copy.parentHomeDeniedTitle}. '
              '${copy.parentHomeDeniedMessage}',
        ),
      ),
      ApScreenSessionExpired<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApSessionExpiredState(
          title: copy.parentHomeExpiredTitle,
          message: copy.parentHomeExpiredMessage,
          semanticLabel:
              '${copy.parentHomeExpiredTitle}. '
              '${copy.parentHomeExpiredMessage}',
          action: ApPrimaryButton(
            label: copy.parentHomeSignInAction,
            onPressed: onSignIn,
          ),
        ),
      ),
      ApScreenReadOnly<ParentHomeSnapshot>(:final value) when value != null =>
        _ParentHomeContent(
          snapshot: value,
          onCreateChildProfile: null,
          onOpenChildProfile: onOpenChildProfile,
          onOpenFamily: onOpenFamily,
          onOpenSecurity: null,
          onOpenSettings: onOpenSettings,
        ),
      ApScreenReadOnly<ParentHomeSnapshot>() => _ParentHomeStatusLayout(
        child: ApReadOnlyState(
          title: copy.parentHomeDeniedTitle,
          message: copy.parentHomeDeniedMessage,
          semanticLabel:
              '${copy.parentHomeDeniedTitle}. ${copy.parentHomeDeniedMessage}',
        ),
      ),
    };
  }
}

final class _ParentHomeStatusLayout extends StatelessWidget {
  const _ParentHomeStatusLayout({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      const _ParentHomeIntroduction(),
      SizedBox(height: ApSpacing.groupSmall),
      ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: child,
      ),
    ],
  );
}

final class _ParentHomeContent extends StatelessWidget {
  const _ParentHomeContent({
    required this.snapshot,
    required this.onCreateChildProfile,
    required this.onOpenChildProfile,
    required this.onOpenFamily,
    required this.onOpenSecurity,
    required this.onOpenSettings,
  });

  final ParentHomeSnapshot snapshot;
  final ParentHomeSnapshotAction? onCreateChildProfile;
  final ParentHomeChildAction? onOpenChildProfile;
  final ParentHomeSnapshotAction? onOpenFamily;
  final ParentHomeSnapshotAction? onOpenSecurity;
  final ParentHomeSnapshotAction? onOpenSettings;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final ApAdaptiveLayout layout = ApAdaptiveLayout.fromWidth(
        MediaQuery.sizeOf(context).width,
      );
      final Widget story = _ParentHomeStory(
        snapshot: snapshot,
        onCreateChildProfile: onCreateChildProfile,
        onOpenChildProfile: onOpenChildProfile,
      );
      final Widget management = _ParentHomeManagement(
        snapshot: snapshot,
        onOpenFamily: onOpenFamily,
        onOpenSecurity: onOpenSecurity,
        onOpenSettings: onOpenSettings,
      );
      if (!layout.isAtLeastExpanded) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            story,
            SizedBox(height: ApSpacing.groupSmall),
            management,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(flex: 3, child: story),
          SizedBox(width: ApSpacing.groupLarge),
          Expanded(flex: 2, child: management),
        ],
      );
    },
  );
}

final class _ParentHomeStory extends StatelessWidget {
  const _ParentHomeStory({
    required this.snapshot,
    required this.onCreateChildProfile,
    required this.onOpenChildProfile,
  });

  final ParentHomeSnapshot snapshot;
  final ParentHomeSnapshotAction? onCreateChildProfile;
  final ParentHomeChildAction? onOpenChildProfile;

  @override
  Widget build(BuildContext context) {
    final ParentHomeChildSummary? child = snapshot.featuredChild;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _ParentHomeIntroduction(),
        SizedBox(height: ApSpacing.groupSmall),
        _ChildFeatureStage(
          child: child,
          onPressed: child == null
              ? onCreateChildProfile == null
                    ? null
                    : () => onCreateChildProfile!(snapshot)
              : onOpenChildProfile == null
              ? null
              : () => onOpenChildProfile!(snapshot, child),
        ),
        SizedBox(height: ApSpacing.cardSmall),
        _CareCircleSummary(snapshot: snapshot),
      ],
    );
  }
}

final class _ParentHomeIntroduction extends StatelessWidget {
  const _ParentHomeIntroduction();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool spacious = ApAdaptiveLayout.fromWidth(
      MediaQuery.sizeOf(context).width,
    ).isAtLeastExpanded;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            copy.parentHomeOverline,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ApColorTokens.teal,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: ApSpacing.cardSmall / 2),
          Semantics(
            header: true,
            child: Text(
              copy.parentHomeTitle,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: ApColorTokens.navy,
                fontSize: spacious
                    ? ApTokens.typographyDisplay * 1.35
                    : ApTokens.typographyDisplay,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ),
          SizedBox(height: ApSpacing.cardSmall / 2),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ApLayoutTokens.readableMaxWidth,
            ),
            child: Text(
              copy.parentHomeMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: ApColorTokens.softInk),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ChildFeatureStage extends StatelessWidget {
  const _ChildFeatureStage({required this.child, required this.onPressed});

  final ParentHomeChildSummary? child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final String name = child?.nickname?.trim().isNotEmpty == true
        ? child!.nickname!.trim()
        : copy.parentHomeUnnamedProfile;
    final Widget portrait = _ChildPortrait(
      name: name,
      semanticLabel: copy.parentHomePortraitLabel(name),
    );
    final Widget detail = _ChildFeatureDetails(
      name: name,
      child: child,
      onPressed: onPressed,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(
              ApColorTokens.teal.withValues(alpha: 0.1),
              ApColorTokens.surface,
            ),
            Color.alphaBlend(
              ApColorTokens.blue.withValues(alpha: 0.08),
              ApColorTokens.surface,
            ),
            Color.alphaBlend(
              ApColorTokens.orange.withValues(alpha: 0.08),
              ApColorTokens.surface,
            ),
          ],
        ),
        border: Border.all(color: ApColorTokens.teal.withValues(alpha: 0.22)),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(ApRadius.stage),
          topRight: Radius.circular(ApRadius.stage),
          bottomLeft: Radius.circular(ApRadius.stage),
          bottomRight: Radius.circular(ApRadius.stage * 2),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.08),
            blurRadius: ApSpacing.groupLarge,
            offset: Offset(0, ApSpacing.cardSmall),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool sideBySide = constraints.maxWidth >= ApBreakpoints.compact;
          return Padding(
            padding: const EdgeInsets.all(ApSpacing.cardLarge),
            child: sideBySide
                ? Row(
                    children: <Widget>[
                      Expanded(child: detail),
                      SizedBox(width: ApSpacing.groupSmall),
                      portrait,
                    ],
                  )
                : Column(
                    children: <Widget>[
                      portrait,
                      SizedBox(height: ApSpacing.cardSmall),
                      detail,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

final class _ChildPortrait extends StatelessWidget {
  const _ChildPortrait({required this.name, required this.semanticLabel});

  final String name;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final String initial = name.characters.first.toUpperCase();
    final double portraitSize = ApComponentTokens.stateIconSize * 3;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: portraitSize + ApSpacing.groupSmall,
          child: CustomPaint(
            painter: _CareOrbitPainter(),
            child: Center(
              child: Container(
                width: portraitSize,
                height: portraitSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[ApColorTokens.teal, ApColorTokens.blue],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ApColorTokens.surface,
                    width: ApSpacing.cardSmall / 3,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: ApColorTokens.blue.withValues(alpha: 0.2),
                      blurRadius: ApSpacing.groupSmall,
                      offset: Offset(0, ApSpacing.cardSmall / 2),
                    ),
                  ],
                ),
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: ApColorTokens.surface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _CareOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint blue = Paint()
      ..color = ApColorTokens.blue.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ApComponentTokens.noticeBorderWidth / 3;
    final Paint orange = Paint()
      ..color = ApColorTokens.orange.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ApComponentTokens.noticeBorderWidth / 3;
    final Rect orbit = Offset.zero & size;
    canvas.drawOval(orbit.deflate(ApSpacing.cardSmall / 3), blue);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.35);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawOval(orbit.deflate(ApSpacing.cardSmall), orange);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CareOrbitPainter oldDelegate) => false;
}

final class _ChildFeatureDetails extends StatelessWidget {
  const _ChildFeatureDetails({
    required this.name,
    required this.child,
    required this.onPressed,
  });

  final String name;
  final ParentHomeChildSummary? child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final TextAlign textAlign =
        MediaQuery.sizeOf(context).width < ApBreakpoints.compact
        ? TextAlign.center
        : TextAlign.start;
    return Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          copy.parentHomeProfileLabel,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: ApColorTokens.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: ApSpacing.cardSmall / 4),
        Text(
          name,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: ApColorTokens.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: ApSpacing.cardSmall / 4),
        Text(
          child == null
              ? copy.parentHomeNoChildMessage
              : '${_ageLabel(copy, child!.ageBand)} · '
                    '${_languageLabel(copy, child!.languageMode)}',
          textAlign: textAlign,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
        SizedBox(height: ApSpacing.cardSmall),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: ApComponentTokens.buttonMinHeight,
          ),
          child: ApPrimaryButton(
            label: child == null
                ? copy.parentHomeCreateProfileAction
                : copy.parentHomeOpenProfileAction,
            onPressed: onPressed,
          ),
        ),
      ],
    );
  }
}

final class _CareCircleSummary extends StatelessWidget {
  const _CareCircleSummary({required this.snapshot});

  final ParentHomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label:
          '${copy.parentHomeCareSummary(snapshot.memberCount)}. '
          '${copy.parentHomePendingSummary(snapshot.pendingInvitationCount)}',
      child: ExcludeSemantics(
        child: Row(
          children: <Widget>[
            _CareAvatarStack(
              adultCount: snapshot.memberCount,
              hasPending: snapshot.pendingInvitationCount > 0,
            ),
            SizedBox(width: ApSpacing.cardSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    copy.parentHomeCareSummary(snapshot.memberCount),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: ApColorTokens.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    copy.parentHomePendingSummary(
                      snapshot.pendingInvitationCount,
                    ),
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
    );
  }
}

final class _CareAvatarStack extends StatelessWidget {
  const _CareAvatarStack({required this.adultCount, required this.hasPending});

  final int adultCount;
  final bool hasPending;

  @override
  Widget build(BuildContext context) {
    final int shownAdults = adultCount.clamp(0, 2);
    final double size = ApComponentTokens.stateIconSize;
    final List<Widget> avatars = <Widget>[
      for (int index = 0; index < shownAdults; index += 1)
        _CareAvatar(
          color: index.isEven ? ApColorTokens.teal : ApColorTokens.navy,
          icon: Icons.person_outline_rounded,
        ),
      if (hasPending)
        _CareAvatar(
          color: ApColorTokens.surface,
          foreground: ApColorTokens.orange,
          icon: Icons.add_rounded,
        ),
    ];
    return SizedBox(
      width:
          size +
          ((avatars.length - 1).clamp(0, avatars.length) *
              (size - ApSpacing.cardSmall / 2)),
      height: size,
      child: Stack(
        children: <Widget>[
          for (int index = 0; index < avatars.length; index += 1)
            Positioned(
              left: index * (size - ApSpacing.cardSmall / 2),
              child: avatars[index],
            ),
        ],
      ),
    );
  }
}

final class _CareAvatar extends StatelessWidget {
  const _CareAvatar({required this.color, required this.icon, this.foreground});

  final Color color;
  final Color? foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: ApComponentTokens.stateIconSize,
    height: ApComponentTokens.stateIconSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(
        color: ApColorTokens.canvas,
        width: ApComponentTokens.noticeBorderWidth / 2,
      ),
    ),
    child: Icon(
      icon,
      color: foreground ?? ApColorTokens.surface,
      size: ApComponentTokens.progressSize,
    ),
  );
}

final class _ParentHomeManagement extends StatelessWidget {
  const _ParentHomeManagement({
    required this.snapshot,
    required this.onOpenFamily,
    required this.onOpenSecurity,
    required this.onOpenSettings,
  });

  final ParentHomeSnapshot snapshot;
  final ParentHomeSnapshotAction? onOpenFamily;
  final ParentHomeSnapshotAction? onOpenSecurity;
  final ParentHomeSnapshotAction? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ApColorTokens.surface.withValues(alpha: 0.94),
        border: Border.all(color: ApColorTokens.border),
        borderRadius: BorderRadius.circular(ApRadius.card),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: ApColorTokens.navy.withValues(alpha: 0.08),
            blurRadius: ApSpacing.groupLarge * 1.5,
            offset: Offset(0, ApSpacing.cardSmall),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ApSpacing.cardLarge,
              ApSpacing.cardLarge,
              ApSpacing.cardLarge,
              ApSpacing.cardSmall / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  copy.parentHomeManageOverline,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: ApColorTokens.teal,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: ApSpacing.cardSmall / 2),
                Semantics(
                  header: true,
                  child: Text(
                    copy.parentHomeManageTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: ApColorTokens.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _ManagementRow(
            icon: Icons.people_alt_outlined,
            color: ApColorTokens.teal,
            title: copy.parentHomeFamilyTitle,
            detail: copy.parentHomeFamilyDetail,
            semanticLabel: copy.parentHomeFamilyActionLabel,
            onTap: onOpenFamily == null ? null : () => onOpenFamily!(snapshot),
          ),
          const ApDivider(),
          _ManagementRow(
            icon: Icons.phonelink_lock_outlined,
            color: ApColorTokens.blue,
            title: copy.parentHomeSecurityTitle,
            detail: copy.parentHomeSecurityDetail,
            semanticLabel: copy.parentHomeSecurityActionLabel,
            onTap: onOpenSecurity == null
                ? null
                : () => onOpenSecurity!(snapshot),
          ),
          const ApDivider(),
          _ManagementRow(
            icon: Icons.tune_rounded,
            color: ApColorTokens.purple,
            title: copy.parentHomeSettingsTitle,
            detail: copy.parentHomeSettingsDetail,
            semanticLabel: copy.parentHomeSettingsActionLabel,
            onTap: onOpenSettings == null
                ? null
                : () => onOpenSettings!(snapshot),
          ),
          const ApDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ApSpacing.cardLarge,
              ApSpacing.cardSmall,
              ApSpacing.cardLarge,
              ApSpacing.cardLarge,
            ),
            child: Text(
              copy.parentHomePrivacyNote,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ManagementRow extends StatelessWidget {
  const _ManagementRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: ApComponentTokens.buttonMinHeight + ApSpacing.groupSmall,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ApSpacing.cardSmall,
              vertical: ApSpacing.cardSmall / 2,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: ApTokens.accessibilityTouchTargetMin,
                  height: ApTokens.accessibilityTouchTargetMin,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(ApRadius.button),
                  ),
                  child: Icon(
                    icon,
                    color: ApColorTokens.surface,
                    size: ApComponentTokens.progressSize,
                  ),
                ),
                SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: ApColorTokens.navy,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      SizedBox(height: ApSpacing.cardSmall / 4),
                      Text(
                        detail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ApColorTokens.softInk,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: ApSpacing.cardSmall / 2),
                Icon(Icons.chevron_right_rounded, color: ApColorTokens.softInk),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _ageLabel(AppLocalizations copy, ChildAgeBand value) => switch (value) {
  ChildAgeBand.zeroToFiveMonths => copy.childProfileCreationAgeZeroToFiveMonths,
  ChildAgeBand.sixToElevenMonths =>
    copy.childProfileCreationAgeSixToElevenMonths,
  ChildAgeBand.twelveToSeventeenMonths =>
    copy.childProfileCreationAgeTwelveToSeventeenMonths,
  ChildAgeBand.eighteenToTwentyThreeMonths =>
    copy.childProfileCreationAgeEighteenToTwentyThreeMonths,
  ChildAgeBand.twentyFourToThirtyFiveMonths =>
    copy.childProfileCreationAgeTwentyFourToThirtyFiveMonths,
  ChildAgeBand.thirtySixToFortySevenMonths =>
    copy.childProfileCreationAgeThirtySixToFortySevenMonths,
  ChildAgeBand.fortyEightToFiftyNineMonths =>
    copy.childProfileCreationAgeFortyEightToFiftyNineMonths,
};

String _languageLabel(AppLocalizations copy, ChildLanguageMode value) =>
    switch (value) {
      ChildLanguageMode.vietnamese =>
        copy.childProfileCreationLanguageVietnamese,
      ChildLanguageMode.bridgeVietnameseEnglish =>
        copy.childProfileCreationLanguageBridge,
      ChildLanguageMode.english => copy.childProfileCreationLanguageEnglish,
    };
