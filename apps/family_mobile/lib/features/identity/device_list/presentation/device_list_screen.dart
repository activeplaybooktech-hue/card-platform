import 'dart:async';
import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/device_list/application/device_list_controller.dart';
import 'package:family_mobile/features/identity/device_list/domain/device_list.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class DeviceListScreen extends ConsumerStatefulWidget {
  const DeviceListScreen({
    required this.routeContext,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onDeviceSelected,
    required this.onSignOutOtherDevices,
    super.key,
  });

  final DeviceListContext routeContext;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final ValueChanged<AdultDeviceSummary>? onDeviceSelected;
  final VoidCallback? onSignOutOtherDevices;

  @override
  ConsumerState<DeviceListScreen> createState() => _DeviceListScreenState();
}

final class _DeviceListScreenState extends ConsumerState<DeviceListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(DeviceListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeContext.currentDeviceId !=
            widget.routeContext.currentDeviceId ||
        oldWidget.routeContext.canManageDevices !=
            widget.routeContext.canManageDevices) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    }
  }

  void _begin() {
    if (!mounted) {
      return;
    }
    final DeviceListController controller = ref.read(
      deviceListControllerProvider.notifier,
    );
    controller.begin(widget.routeContext);
    unawaited(controller.load());
  }

  @override
  Widget build(BuildContext context) {
    final DeviceListModel model = ref.watch(deviceListControllerProvider);
    return DeviceListView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onRetry: () => ref.read(deviceListControllerProvider.notifier).retry(),
      onSelect: (AdultDeviceSummary device) => ref
          .read(deviceListControllerProvider.notifier)
          .selectForReview(device),
      onRequestSignOutOthers: () => ref
          .read(deviceListControllerProvider.notifier)
          .requestSignOutOthers(),
      onCancelConfirmation: () =>
          ref.read(deviceListControllerProvider.notifier).cancelConfirmation(),
      onSignIn: widget.onSignIn,
      onDeviceSelected: widget.onDeviceSelected,
      onSignOutOtherDevices: widget.onSignOutOtherDevices,
    );
  }
}

final class DeviceListView extends StatelessWidget {
  const DeviceListView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onSelect,
    required this.onRequestSignOutOthers,
    required this.onCancelConfirmation,
    required this.onSignIn,
    required this.onDeviceSelected,
    required this.onSignOutOtherDevices,
    super.key,
  });

  final DeviceListModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final ValueChanged<AdultDeviceSummary>? onSelect;
  final VoidCallback? onRequestSignOutOthers;
  final VoidCallback? onCancelConfirmation;
  final VoidCallback? onSignIn;
  final ValueChanged<AdultDeviceSummary>? onDeviceSelected;
  final VoidCallback? onSignOutOtherDevices;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _DeviceListVisualState visualState = resolveDeviceListVisualState(
      context,
      model,
    );
    final _DeviceListVisualCopy visualCopy = deviceListVisualCopy(
      copy,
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
                  backSemanticLabel: copy.deviceListBackLabel,
                  logoSemanticLabel: copy.logoSemanticLabel,
                  helpLabel: copy.deviceListHelpAction,
                  onBack: onBack,
                  onHelp: onHelp,
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ApStateView<DeviceListSnapshot>.custom(
                state: model.screenState,
                customBuilder:
                    (
                      BuildContext context,
                      ApScreenState<DeviceListSnapshot> state,
                    ) => ApStateTransition(
                      duration: ApMotionTokens.component,
                      child: _DeviceListBody(
                        key: ValueKey<String>(visualState.name),
                        model: model,
                        visualState: visualState,
                        visualCopy: visualCopy,
                        copy: copy,
                        onBack: onBack,
                        onHelp: onHelp,
                        onRetry: onRetry,
                        onSelect: onSelect,
                        onRequestSignOutOthers: onRequestSignOutOthers,
                        onCancelConfirmation: onCancelConfirmation,
                        onSignIn: onSignIn,
                        onDeviceSelected: onDeviceSelected,
                        onSignOutOtherDevices: onSignOutOtherDevices,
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

final class _DeviceListBody extends StatelessWidget {
  const _DeviceListBody({
    required this.model,
    required this.visualState,
    required this.visualCopy,
    required this.copy,
    required this.onBack,
    required this.onHelp,
    required this.onRetry,
    required this.onSelect,
    required this.onRequestSignOutOthers,
    required this.onCancelConfirmation,
    required this.onSignIn,
    required this.onDeviceSelected,
    required this.onSignOutOtherDevices,
    super.key,
  });

  final DeviceListModel model;
  final _DeviceListVisualState visualState;
  final _DeviceListVisualCopy visualCopy;
  final AppLocalizations copy;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;
  final ValueChanged<AdultDeviceSummary>? onSelect;
  final VoidCallback? onRequestSignOutOthers;
  final VoidCallback? onCancelConfirmation;
  final VoidCallback? onSignIn;
  final ValueChanged<AdultDeviceSummary>? onDeviceSelected;
  final VoidCallback? onSignOutOtherDevices;

  DeviceListSnapshot? get _visibleSnapshot => switch (model.screenState) {
    ApScreenContent<DeviceListSnapshot>(:final value) => value,
    ApScreenReadOnly<DeviceListSnapshot>(:final value) => value,
    ApScreenOfflineWithCache<DeviceListSnapshot>(:final value) => value,
    _ => model.lastKnown,
  };

  bool get _protected =>
      visualState == _DeviceListVisualState.blocking ||
      visualState == _DeviceListVisualState.permissionDenied ||
      visualState == _DeviceListVisualState.sessionExpired;

  bool get _readOnly =>
      visualState == _DeviceListVisualState.offline ||
      visualState == _DeviceListVisualState.readOnly ||
      visualState == _DeviceListVisualState.recoverable;

  @override
  Widget build(BuildContext context) {
    final DeviceListSnapshot? snapshot = _visibleSnapshot;
    final bool loading = visualState == _DeviceListVisualState.loading;
    final bool confirmation =
        visualState == _DeviceListVisualState.confirmation;
    final bool destructive =
        visualState == _DeviceListVisualState.destructiveConfirmation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DeviceOrbitHero(
          semanticLabel: copy.deviceListIllustrationLabel,
          tone: visualCopy.tone,
          reducedMotion:
              visualState == _DeviceListVisualState.reducedMotion ||
              MediaQuery.disableAnimationsOf(context),
          currentOnly:
              visualState == _DeviceListVisualState.empty ||
              visualState == _DeviceListVisualState.success,
          protected: _protected,
        ),
        const SizedBox(height: 10),
        ApTrustIdentityCopy(
          overline: visualCopy.overline,
          title: visualCopy.title,
          message: visualCopy.message,
        ),
        const SizedBox(height: ApSpacing.cardSmall),
        if (loading)
          const _DeviceListLoadingSurface()
        else if (confirmation)
          _DeviceConfirmationCard(
            device: model.selectedDevice,
            copy: copy,
            destructive: false,
          )
        else if (destructive)
          _DeviceConfirmationCard(
            device: snapshot?.currentDevice,
            copy: copy,
            destructive: true,
          )
        else if (!_protected &&
            visualState != _DeviceListVisualState.empty &&
            snapshot != null)
          _DeviceListSurface(
            snapshot: snapshot,
            copy: copy,
            readOnly: _readOnly,
            onSelect: onSelect,
          )
        else
          _DeviceListResult(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
          ),
        const SizedBox(height: 12),
        if (!_protected &&
            visualState != _DeviceListVisualState.empty &&
            !loading)
          _DeviceListNotice(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
          ),
        if (loading) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall),
          _DeviceListNotice(
            title: visualCopy.noticeTitle,
            message: visualCopy.noticeMessage,
            tone: visualCopy.tone,
            loading: true,
          ),
        ],
        const SizedBox(height: ApSpacing.cardSmall),
        ApPrimaryButton(
          key: const ValueKey<String>('device-list-primary'),
          label: visualCopy.primaryAction,
          onPressed: loading ? null : _primaryAction(snapshot),
          loading: loading,
          loadingSemanticLabel: visualCopy.primaryAction,
          trailingIcon: loading ? null : Icons.arrow_forward_rounded,
        ),
        if (visualCopy.secondaryAction.isNotEmpty) ...<Widget>[
          const SizedBox(height: ApSpacing.cardSmall / 2),
          ApTertiaryButton(
            key: const ValueKey<String>('device-list-secondary'),
            label: visualCopy.secondaryAction,
            onPressed: loading ? null : _secondaryAction(),
          ),
        ],
        const SizedBox(height: ApSpacing.cardSmall / 2),
        Text(
          copy.deviceListFootnote,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
  }

  VoidCallback? _primaryAction(DeviceListSnapshot? snapshot) =>
      switch (visualState) {
        _DeviceListVisualState.loading => null,
        _DeviceListVisualState.empty ||
        _DeviceListVisualState.recoverable ||
        _DeviceListVisualState.offline => onRetry,
        _DeviceListVisualState.blocking ||
        _DeviceListVisualState.permissionDenied ||
        _DeviceListVisualState.readOnly => onBack,
        _DeviceListVisualState.sessionExpired => onSignIn,
        _DeviceListVisualState.confirmation =>
          model.selectedDevice == null
              ? onBack
              : () => onDeviceSelected?.call(model.selectedDevice!),
        _DeviceListVisualState.destructiveConfirmation => onSignOutOtherDevices,
        _DeviceListVisualState.standard ||
        _DeviceListVisualState.success ||
        _DeviceListVisualState.reducedMotion ||
        _DeviceListVisualState.largeText =>
          snapshot?.firstDeviceNeedingReview == null
              ? onBack
              : () => onSelect?.call(snapshot!.firstDeviceNeedingReview!),
      };

  VoidCallback? _secondaryAction() => switch (visualState) {
    _DeviceListVisualState.standard ||
    _DeviceListVisualState.reducedMotion ||
    _DeviceListVisualState.largeText => onRequestSignOutOthers,
    _DeviceListVisualState.confirmation ||
    _DeviceListVisualState.destructiveConfirmation => onCancelConfirmation,
    _DeviceListVisualState.blocking ||
    _DeviceListVisualState.permissionDenied ||
    _DeviceListVisualState.readOnly => onHelp,
    _ => onBack,
  };
}

final class _DeviceListSurface extends StatelessWidget {
  const _DeviceListSurface({
    required this.snapshot,
    required this.copy,
    required this.readOnly,
    required this.onSelect,
  });

  final DeviceListSnapshot snapshot;
  final AppLocalizations copy;
  final bool readOnly;
  final ValueChanged<AdultDeviceSummary>? onSelect;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: copy.deviceListRecentDevicesTitle,
    child: ExcludeSemantics(
      excluding: false,
      child: ApTrustIdentityFormSurface(
        padding: EdgeInsets.zero,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ApSpacing.cardSmall,
                vertical: ApSpacing.cardSmall,
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final String title =
                      snapshot.devices.length == 1 &&
                          snapshot.currentDevice != null
                      ? copy.deviceListCurrentDeviceTitle
                      : copy.deviceListRecentDevicesTitle;
                  final Widget count = Text(
                    copy.deviceListDeviceCount(snapshot.devices.length),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
                    ),
                  );
                  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7 ||
                      constraints.maxWidth < 260) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 4),
                        count,
                      ],
                    );
                  }
                  return Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      count,
                    ],
                  );
                },
              ),
            ),
            for (
              var index = 0;
              index < snapshot.devices.length;
              index += 1
            ) ...<Widget>[
              if (index > 0) const ApDivider(),
              _DeviceRow(
                device: snapshot.devices[index],
                copy: copy,
                readOnly: readOnly,
                onPressed: readOnly || snapshot.devices[index].isRevoked
                    ? null
                    : () => onSelect?.call(snapshot.devices[index]),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

final class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.copy,
    required this.readOnly,
    required this.onPressed,
  });

  final AdultDeviceSummary device;
  final AppLocalizations copy;
  final bool readOnly;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final bool reflow = MediaQuery.sizeOf(context).width < 360 || scale >= 1.7;
    final String name = _deviceName(copy, device);
    final String platform = _platformLabel(copy, device.platform);
    final String activity = device.lastSeenAtUtc == null
        ? copy.deviceListNeverActive
        : copy.deviceListLastActive(
            _formatDeviceTime(context, device.lastSeenAtUtc!),
          );
    final String status = device.isCurrentDevice
        ? copy.deviceListCurrentLabel
        : _trustLabel(copy, device.trustState);
    final Color statusColor = _deviceStatusColor(device);
    final Widget icon = _DeviceGlyph(platform: device.platform);
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(name, style: Theme.of(context).textTheme.labelLarge),
        Text(
          platform,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
        Text(
          activity,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
        ),
      ],
    );
    final Widget statusAndAction = Column(
      crossAxisAlignment: reflow
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                status,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: ApColorTokens.softInk),
              ),
            ),
          ],
        ),
        if (!readOnly && onPressed != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onPressed,
              child: Text(copy.deviceListDetailsAction),
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      label: '$name. $platform. $activity. $status.',
      button: onPressed != null,
      enabled: onPressed != null,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: reflow
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      icon,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            details,
                            const SizedBox(height: 2),
                            statusAndAction,
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: <Widget>[
                      icon,
                      const SizedBox(width: 10),
                      Expanded(child: details),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 96),
                        child: statusAndAction,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

final class _DeviceGlyph extends StatelessWidget {
  const _DeviceGlyph({required this.platform});

  final AdultDevicePlatform platform;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 50,
    decoration: BoxDecoration(
      color: platform == AdultDevicePlatform.ios
          ? ApColorTokens.teal
          : ApColorTokens.navy,
      borderRadius: BorderRadius.circular(11),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.navy.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Icon(
      platform == AdultDevicePlatform.web
          ? Icons.laptop_windows_rounded
          : Icons.smartphone_rounded,
      color: ApColorTokens.surface,
      size: 27,
    ),
  );
}

final class _DeviceListLoadingSurface extends StatelessWidget {
  const _DeviceListLoadingSurface();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: AppLocalizations.of(context).deviceListLoadingTitle,
    child: ExcludeSemantics(
      child: ApTrustIdentityFormSurface(
        padding: const EdgeInsets.all(ApSpacing.cardSmall),
        child: Column(
          children: List<Widget>.generate(
            3,
            (int index) => Padding(
              padding: const EdgeInsets.symmetric(
                vertical: ApSpacing.cardSmall / 2,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 50,
                    decoration: BoxDecoration(
                      color: ApColorTokens.border,
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  const SizedBox(width: ApSpacing.cardSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _skeleton(width: 150),
                        const SizedBox(height: 7),
                        _skeleton(width: 220),
                        const SizedBox(height: 7),
                        _skeleton(width: 170),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  static Widget _skeleton({required double width}) => Container(
    height: 9,
    width: width,
    decoration: BoxDecoration(
      color: ApColorTokens.border,
      borderRadius: BorderRadius.circular(ApRadius.input),
    ),
  );
}

final class _DeviceConfirmationCard extends StatelessWidget {
  const _DeviceConfirmationCard({
    required this.device,
    required this.copy,
    required this.destructive,
  });

  final AdultDeviceSummary? device;
  final AppLocalizations copy;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final AdultDeviceSummary? value = device;
    final String name = value == null
        ? copy.deviceListRecentDevicesTitle
        : _deviceName(copy, value);
    final String detail = destructive
        ? copy.deviceListDestructiveMessage
        : value?.lastSeenAtUtc == null
        ? copy.deviceListNeverActive
        : copy.deviceListLastActive(
            _formatDeviceTime(context, value!.lastSeenAtUtc!),
          );
    final Color tone = destructive
        ? Theme.of(context).colorScheme.error
        : ApColorTokens.orange;
    return Semantics(
      container: true,
      label: '$name. $detail',
      child: ExcludeSemantics(
        child: ApTrustIdentityFormSurface(
          child: Row(
            children: <Widget>[
              value == null
                  ? Icon(
                      Icons.devices_rounded,
                      size: 42,
                      color: ApColorTokens.navy,
                    )
                  : _DeviceGlyph(platform: value.platform),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ApColorTokens.softInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              CircleAvatar(
                backgroundColor: tone.withValues(alpha: 0.1),
                foregroundColor: tone,
                child: Icon(
                  destructive
                      ? Icons.logout_rounded
                      : Icons.help_outline_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _DeviceListNotice extends StatelessWidget {
  const _DeviceListNotice({
    required this.title,
    required this.message,
    required this.tone,
    this.loading = false,
  });

  final String title;
  final String message;
  final _DeviceListTone tone;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Color color = _toneColor(context, tone);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: color.withValues(alpha: 0.28)),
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
                      : Icon(_toneIcon(tone), color: color, size: 23),
                ),
                const SizedBox(width: ApSpacing.cardSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: Theme.of(context).textTheme.labelLarge,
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
}

final class _DeviceListResult extends StatelessWidget {
  const _DeviceListResult({
    required this.title,
    required this.message,
    required this.tone,
  });

  final String title;
  final String message;
  final _DeviceListTone tone;

  @override
  Widget build(BuildContext context) {
    final Color color = _toneColor(context, tone);
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $message',
      child: ExcludeSemantics(
        child: ApTrustIdentityFormSurface(
          child: Column(
            children: <Widget>[
              CircleAvatar(
                radius: 26,
                backgroundColor: color.withValues(alpha: 0.1),
                foregroundColor: color,
                child: Icon(_toneIcon(tone)),
              ),
              const SizedBox(height: ApSpacing.cardSmall),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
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
}

final class _DeviceOrbitHero extends StatefulWidget {
  const _DeviceOrbitHero({
    required this.semanticLabel,
    required this.tone,
    required this.reducedMotion,
    required this.currentOnly,
    required this.protected,
  });

  final String semanticLabel;
  final _DeviceListTone tone;
  final bool reducedMotion;
  final bool currentOnly;
  final bool protected;

  @override
  State<_DeviceOrbitHero> createState() => _DeviceOrbitHeroState();
}

final class _DeviceOrbitHeroState extends State<_DeviceOrbitHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(_DeviceOrbitHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      _syncMotion();
    }
  }

  void _syncMotion() {
    if (widget.reducedMotion || MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color tone = _toneColor(context, widget.tone);
    final double opacity = widget.protected ? 0.36 : 1;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 116,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              final double phase = _controller.value * math.pi * 2;
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: 118,
                    height: 118,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          ApColorTokens.teal.withValues(alpha: 0.12),
                          ApColorTokens.teal.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: -0.1 + (math.sin(phase) * 0.025),
                    child: Container(
                      width: 246,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: tone.withValues(alpha: 0.34)),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: 0.14 - (math.sin(phase) * 0.02),
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: ApColorTokens.blue.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: opacity,
                    child: Transform.translate(
                      offset: Offset(0, math.sin(phase) * 2),
                      child: _HeroDevice(
                        width: 48,
                        height: 76,
                        color: ApColorTokens.navy,
                        icon: Icons.smartphone_rounded,
                      ),
                    ),
                  ),
                  if (!widget.currentOnly)
                    Positioned(
                      left: 50,
                      top: 62,
                      child: Opacity(
                        opacity: opacity,
                        child: _HeroDevice(
                          width: 58,
                          height: 38,
                          color: ApColorTokens.navy,
                          icon: Icons.laptop_windows_rounded,
                        ),
                      ),
                    ),
                  if (!widget.currentOnly)
                    Positioned(
                      right: 56,
                      top: 50,
                      child: Opacity(
                        opacity: opacity,
                        child: _HeroDevice(
                          width: 38,
                          height: 60,
                          color: ApColorTokens.teal,
                          icon: Icons.smartphone_rounded,
                        ),
                      ),
                    ),
                  Align(
                    alignment: const Alignment(0.36, 0.02),
                    child: Transform.translate(
                      offset: const Offset(0, 4),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ApColorTokens.teal,
                          border: Border.all(
                            color: ApColorTokens.surface,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _HeroDevice extends StatelessWidget {
  const _HeroDevice({
    required this.width,
    required this.height,
    required this.color,
    required this.icon,
  });

  final double width;
  final double height;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: ApColorTokens.surface,
      borderRadius: BorderRadius.circular(13),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.navy.withValues(alpha: 0.12),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    padding: const EdgeInsets.all(5),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icon, color: ApColorTokens.surface, size: width * 0.52),
    ),
  );
}

enum _DeviceListVisualState {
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
  destructiveConfirmation,
  reducedMotion,
  largeText,
}

enum _DeviceListTone {
  standard,
  loading,
  success,
  warning,
  blocking,
  offline,
  denied,
  expired,
  readOnly,
  confirmation,
  destructive,
}

final class _DeviceListVisualCopy {
  const _DeviceListVisualCopy({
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
  final _DeviceListTone tone;
}

_DeviceListVisualState resolveDeviceListVisualState(
  BuildContext context,
  DeviceListModel model,
) {
  if (model.step == DeviceListViewStep.confirmation) {
    return _DeviceListVisualState.confirmation;
  }
  if (model.step == DeviceListViewStep.destructiveConfirmation) {
    return _DeviceListVisualState.destructiveConfirmation;
  }
  if (model.step == DeviceListViewStep.success) {
    return _DeviceListVisualState.success;
  }
  return switch (model.screenState) {
    ApScreenInitial<DeviceListSnapshot>() ||
    ApScreenLoading<DeviceListSnapshot>() => _DeviceListVisualState.loading,
    ApScreenEmpty<DeviceListSnapshot>() => _DeviceListVisualState.empty,
    ApScreenOfflineWithCache<DeviceListSnapshot>() ||
    ApScreenOfflineWithoutCache<DeviceListSnapshot>() =>
      _DeviceListVisualState.offline,
    ApScreenRecoverableError<DeviceListSnapshot>() =>
      _DeviceListVisualState.recoverable,
    ApScreenBlockingError<DeviceListSnapshot>() =>
      _DeviceListVisualState.blocking,
    ApScreenPermissionRequired<DeviceListSnapshot>() ||
    ApScreenPermissionDenied<DeviceListSnapshot>() =>
      _DeviceListVisualState.permissionDenied,
    ApScreenSessionExpired<DeviceListSnapshot>() =>
      _DeviceListVisualState.sessionExpired,
    ApScreenReadOnly<DeviceListSnapshot>() => _DeviceListVisualState.readOnly,
    ApScreenContent<DeviceListSnapshot>() =>
      MediaQuery.disableAnimationsOf(context)
          ? _DeviceListVisualState.reducedMotion
          : MediaQuery.textScalerOf(context).scale(1) >= 1.7
          ? _DeviceListVisualState.largeText
          : _DeviceListVisualState.standard,
  };
}

_DeviceListVisualCopy deviceListVisualCopy(
  AppLocalizations copy,
  _DeviceListVisualState state,
) => switch (state) {
  _DeviceListVisualState.standard => _DeviceListVisualCopy(
    overline: copy.deviceListDefaultOverline,
    title: copy.deviceListDefaultTitle,
    message: copy.deviceListDefaultMessage,
    noticeTitle: copy.deviceListRecentDevicesTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListReviewAction,
    secondaryAction: copy.deviceListSignOutOthersAction,
    tone: _DeviceListTone.standard,
  ),
  _DeviceListVisualState.loading => _DeviceListVisualCopy(
    overline: copy.deviceListLoadingOverline,
    title: copy.deviceListLoadingTitle,
    message: copy.deviceListLoadingMessage,
    noticeTitle: copy.deviceListLoadingTitle,
    noticeMessage: copy.deviceListLoadingNotice,
    primaryAction: copy.deviceListLoadingTitle,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.loading,
  ),
  _DeviceListVisualState.empty => _DeviceListVisualCopy(
    overline: copy.deviceListEmptyOverline,
    title: copy.deviceListEmptyTitle,
    message: copy.deviceListEmptyMessage,
    noticeTitle: copy.deviceListEmptyTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListRetryAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.standard,
  ),
  _DeviceListVisualState.success => _DeviceListVisualCopy(
    overline: copy.deviceListSuccessOverline,
    title: copy.deviceListSuccessTitle,
    message: copy.deviceListSuccessMessage,
    noticeTitle: copy.deviceListSuccessTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListViewCurrentAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.success,
  ),
  _DeviceListVisualState.recoverable => _DeviceListVisualCopy(
    overline: copy.deviceListRecoverableOverline,
    title: copy.deviceListRecoverableTitle,
    message: copy.deviceListRecoverableMessage,
    noticeTitle: copy.deviceListRecoverableTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListRetryAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.warning,
  ),
  _DeviceListVisualState.blocking => _DeviceListVisualCopy(
    overline: copy.deviceListBlockingOverline,
    title: copy.deviceListBlockingTitle,
    message: copy.deviceListBlockingMessage,
    noticeTitle: copy.deviceListBlockingTitle,
    noticeMessage: copy.deviceListProtectedNotice,
    primaryAction: copy.deviceListBackAction,
    secondaryAction: copy.deviceListHelpAction,
    tone: _DeviceListTone.blocking,
  ),
  _DeviceListVisualState.offline => _DeviceListVisualCopy(
    overline: copy.deviceListOfflineOverline,
    title: copy.deviceListOfflineTitle,
    message: copy.deviceListOfflineMessage,
    noticeTitle: copy.deviceListOfflineTitle,
    noticeMessage: copy.deviceListOfflineNotice,
    primaryAction: copy.deviceListReconnectAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.offline,
  ),
  _DeviceListVisualState.permissionDenied => _DeviceListVisualCopy(
    overline: copy.deviceListDeniedOverline,
    title: copy.deviceListDeniedTitle,
    message: copy.deviceListDeniedMessage,
    noticeTitle: copy.deviceListDeniedTitle,
    noticeMessage: copy.deviceListProtectedNotice,
    primaryAction: copy.deviceListBackAction,
    secondaryAction: copy.deviceListHelpAction,
    tone: _DeviceListTone.denied,
  ),
  _DeviceListVisualState.sessionExpired => _DeviceListVisualCopy(
    overline: copy.deviceListExpiredOverline,
    title: copy.deviceListExpiredTitle,
    message: copy.deviceListExpiredMessage,
    noticeTitle: copy.deviceListExpiredTitle,
    noticeMessage: copy.deviceListProtectedNotice,
    primaryAction: copy.deviceListSignInAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.expired,
  ),
  _DeviceListVisualState.readOnly => _DeviceListVisualCopy(
    overline: copy.deviceListReadOnlyOverline,
    title: copy.deviceListReadOnlyTitle,
    message: copy.deviceListReadOnlyMessage,
    noticeTitle: copy.deviceListReadOnlyTitle,
    noticeMessage: copy.deviceListReadOnlyNotice,
    primaryAction: copy.deviceListBackAction,
    secondaryAction: copy.deviceListHelpAction,
    tone: _DeviceListTone.readOnly,
  ),
  _DeviceListVisualState.confirmation => _DeviceListVisualCopy(
    overline: copy.deviceListConfirmationOverline,
    title: copy.deviceListConfirmationTitle,
    message: copy.deviceListConfirmationMessage,
    noticeTitle: copy.deviceListConfirmationTitle,
    noticeMessage: copy.deviceListConfirmationNotice,
    primaryAction: copy.deviceListCheckAction,
    secondaryAction: copy.deviceListBackAction,
    tone: _DeviceListTone.confirmation,
  ),
  _DeviceListVisualState.destructiveConfirmation => _DeviceListVisualCopy(
    overline: copy.deviceListDestructiveOverline,
    title: copy.deviceListDestructiveTitle,
    message: copy.deviceListDestructiveMessage,
    noticeTitle: copy.deviceListDestructiveTitle,
    noticeMessage: copy.deviceListDestructiveNotice,
    primaryAction: copy.deviceListConfirmSignOutAction,
    secondaryAction: copy.deviceListCancelAction,
    tone: _DeviceListTone.destructive,
  ),
  _DeviceListVisualState.reducedMotion => _DeviceListVisualCopy(
    overline: copy.deviceListDefaultOverline,
    title: copy.deviceListDefaultTitle,
    message: copy.deviceListReducedMotionMessage,
    noticeTitle: copy.deviceListRecentDevicesTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListReviewAction,
    secondaryAction: copy.deviceListSignOutOthersAction,
    tone: _DeviceListTone.standard,
  ),
  _DeviceListVisualState.largeText => _DeviceListVisualCopy(
    overline: copy.deviceListDefaultOverline,
    title: copy.deviceListDefaultTitle,
    message: copy.deviceListLargeTextMessage,
    noticeTitle: copy.deviceListRecentDevicesTitle,
    noticeMessage: copy.deviceListNoChangeNotice,
    primaryAction: copy.deviceListReviewAction,
    secondaryAction: copy.deviceListSignOutOthersAction,
    tone: _DeviceListTone.standard,
  ),
};

String _deviceName(AppLocalizations copy, AdultDeviceSummary device) {
  final String? name = device.displayName?.trim();
  if (name != null && name.isNotEmpty) {
    return name;
  }
  return switch (device.platform) {
    AdultDevicePlatform.android => copy.deviceListUnnamedAndroid,
    AdultDevicePlatform.ios => copy.deviceListUnnamedIos,
    AdultDevicePlatform.web => copy.deviceListUnnamedWeb,
  };
}

String _platformLabel(AppLocalizations copy, AdultDevicePlatform platform) =>
    switch (platform) {
      AdultDevicePlatform.android => copy.deviceListAndroidPlatform,
      AdultDevicePlatform.ios => copy.deviceListIosPlatform,
      AdultDevicePlatform.web => copy.deviceListWebPlatform,
    };

String _trustLabel(AppLocalizations copy, AdultDeviceTrustState state) =>
    switch (state) {
      AdultDeviceTrustState.untrusted => copy.deviceListUntrustedLabel,
      AdultDeviceTrustState.trustPending => copy.deviceListPendingLabel,
      AdultDeviceTrustState.trusted => copy.deviceListTrustedLabel,
      AdultDeviceTrustState.revoked => copy.deviceListRevokedLabel,
    };

Color _deviceStatusColor(AdultDeviceSummary device) {
  if (device.isCurrentDevice) {
    return ApColorTokens.teal;
  }
  return switch (device.trustState) {
    AdultDeviceTrustState.untrusted ||
    AdultDeviceTrustState.trustPending => ApColorTokens.orange,
    AdultDeviceTrustState.trusted => ApColorTokens.teal,
    AdultDeviceTrustState.revoked => ApColorTokens.softInk,
  };
}

String _formatDeviceTime(BuildContext context, DateTime value) {
  final DateTime local = value.toLocal();
  final MaterialLocalizations material = MaterialLocalizations.of(context);
  final String time = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(local),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$time · ${material.formatShortDate(local)}';
}

Color _toneColor(BuildContext context, _DeviceListTone tone) => switch (tone) {
  _DeviceListTone.standard ||
  _DeviceListTone.success ||
  _DeviceListTone.readOnly => ApColorTokens.teal,
  _DeviceListTone.loading => ApColorTokens.blue,
  _DeviceListTone.warning ||
  _DeviceListTone.offline ||
  _DeviceListTone.confirmation => ApColorTokens.orange,
  _DeviceListTone.blocking ||
  _DeviceListTone.denied ||
  _DeviceListTone.destructive => Theme.of(context).colorScheme.error,
  _DeviceListTone.expired => ApColorTokens.purple,
};

IconData _toneIcon(_DeviceListTone tone) => switch (tone) {
  _DeviceListTone.standard || _DeviceListTone.success => Icons.check_rounded,
  _DeviceListTone.loading => Icons.sync_rounded,
  _DeviceListTone.warning ||
  _DeviceListTone.offline => Icons.sync_problem_rounded,
  _DeviceListTone.blocking ||
  _DeviceListTone.denied => Icons.lock_outline_rounded,
  _DeviceListTone.expired => Icons.history_rounded,
  _DeviceListTone.readOnly => Icons.visibility_outlined,
  _DeviceListTone.confirmation => Icons.help_outline_rounded,
  _DeviceListTone.destructive => Icons.logout_rounded,
};
