import 'dart:math' as math;

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/household/data_transparency/application/data_transparency_controller.dart';
import 'package:family_mobile/features/household/data_transparency/domain/data_transparency.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class DataTransparencyScreen extends ConsumerStatefulWidget {
  const DataTransparencyScreen({
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    this.onChoicesRequested,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onHelp;
  final VoidCallback onSignIn;
  final VoidCallback? onChoicesRequested;

  @override
  ConsumerState<DataTransparencyScreen> createState() =>
      _DataTransparencyScreenState();
}

final class _DataTransparencyScreenState
    extends ConsumerState<DataTransparencyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(dataTransparencyControllerProvider.notifier).begin();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final DataTransparencyModel model = ref.watch(
      dataTransparencyControllerProvider,
    );
    final DataTransparencyController controller = ref.read(
      dataTransparencyControllerProvider.notifier,
    );
    final _DataTransparencyVisualState visualState = _resolveVisualState(
      context,
      model.screenState,
    );

    return DataTransparencyView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onPrimary: visualState == _DataTransparencyVisualState.loading
          ? null
          : () {
              switch (visualState) {
                case _DataTransparencyVisualState.initial:
                case _DataTransparencyVisualState.success:
                case _DataTransparencyVisualState.reducedMotion:
                case _DataTransparencyVisualState.largeText:
                  controller.showConfirmation();
                case _DataTransparencyVisualState.confirmation:
                  final VoidCallback? destination = widget.onChoicesRequested;
                  if (destination == null) {
                    controller.showUnavailable();
                  } else {
                    destination();
                  }
                case _DataTransparencyVisualState.recoverable:
                case _DataTransparencyVisualState.offline:
                  controller.retry();
                case _DataTransparencyVisualState.blocking:
                  widget.onBack();
                case _DataTransparencyVisualState.expired:
                  widget.onSignIn();
                case _DataTransparencyVisualState.readOnly:
                  controller.begin();
                case _DataTransparencyVisualState.loading:
                  break;
              }
            },
      onSecondary: visualState == _DataTransparencyVisualState.blocking
          ? widget.onHelp
          : visualState == _DataTransparencyVisualState.confirmation
          ? controller.begin
          : widget.onBack,
    );
  }
}

final class DataTransparencyView extends StatelessWidget {
  const DataTransparencyView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final DataTransparencyModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustDataHeader(
            backSemanticLabel: copy.backAction,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.dataTransparencyHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApStateView<DataTransparencyContent>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<DataTransparencyContent> state,
                ) {
                  final _DataTransparencyVisualState visualState =
                      _resolveVisualState(context, state);
                  final _DataTransparencyCopy visualCopy = _copyFor(
                    copy,
                    visualState,
                  );
                  return ApStateTransition(
                    duration: ApMotionTokens.component,
                    child: _DataTransparencyBody(
                      key: ValueKey<_DataTransparencyVisualState>(visualState),
                      visualState: visualState,
                      copy: visualCopy,
                      mapSemanticLabel: copy.dataTransparencyMapLabel,
                      principlesSemanticLabel:
                          copy.dataTransparencyPrinciplesLabel,
                      coreTitle: copy.dataTransparencyCoreTitle,
                      coreMessage: copy.dataTransparencyCoreMessage,
                      nodePurpose: copy.dataTransparencyNodePurpose,
                      nodeMinimum: copy.dataTransparencyNodeMinimum,
                      nodeReview: copy.dataTransparencyNodeReview,
                      onPrimary: onPrimary,
                      onSecondary: onSecondary,
                    ),
                  );
                },
          ),
        ],
      ),
    );
  }
}

final class _DataTransparencyBody extends StatelessWidget {
  const _DataTransparencyBody({
    required this.visualState,
    required this.copy,
    required this.mapSemanticLabel,
    required this.principlesSemanticLabel,
    required this.coreTitle,
    required this.coreMessage,
    required this.nodePurpose,
    required this.nodeMinimum,
    required this.nodeReview,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final _DataTransparencyVisualState visualState;
  final _DataTransparencyCopy copy;
  final String mapSemanticLabel;
  final String principlesSemanticLabel;
  final String coreTitle;
  final String coreMessage;
  final String nodePurpose;
  final String nodeMinimum;
  final String nodeReview;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final Size window = MediaQuery.sizeOf(context);
      final bool wideShort =
          constraints.maxWidth >= ApBreakpoints.medium && window.height < 900;
      final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.7;
      final Widget introduction = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _TransparentDataMap(
            visualState: visualState,
            semanticLabel: mapSemanticLabel,
            coreTitle: coreTitle,
            coreMessage: coreMessage,
            nodePurpose: nodePurpose,
            nodeMinimum: nodeMinimum,
            nodeReview: nodeReview,
            compact: constraints.maxWidth < ApBreakpoints.compact,
            largeText: largeText,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          _TransparencyHeading(copy: copy),
        ],
      );
      final Widget decisions = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _TransparencyPrinciples(
            semanticLabel: principlesSemanticLabel,
            details: copy.details,
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          _TransparencyStatus(visualState: visualState, message: copy.status),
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
                  loading: visualState == _DataTransparencyVisualState.loading,
                  loadingSemanticLabel: copy.status,
                  trailingIcon:
                      visualState == _DataTransparencyVisualState.loading
                      ? null
                      : Icons.arrow_forward_rounded,
                  onPressed: onPrimary,
                ),
                const SizedBox(height: ApSpacing.cardSmall / 2),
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

      if (wideShort) {
        return Padding(
          padding: const EdgeInsets.only(top: ApSpacing.cardSmall),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: introduction),
              const SizedBox(width: ApSpacing.groupLarge),
              Expanded(child: decisions),
            ],
          ),
        );
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          introduction,
          const SizedBox(height: ApSpacing.cardSmall),
          decisions,
        ],
      );
    },
  );
}

final class _TransparencyHeading extends StatelessWidget {
  const _TransparencyHeading({required this.copy});

  final _DataTransparencyCopy copy;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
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

final class _TransparencyPrinciples extends StatelessWidget {
  const _TransparencyPrinciples({
    required this.semanticLabel,
    required this.details,
  });

  final String semanticLabel;
  final List<_DataTransparencyDetail> details;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: ApTrustIdentityFormSurface(
          child: Column(
            children: <Widget>[
              for (var index = 0; index < details.length; index += 1) ...[
                _TransparencyPrinciple(
                  number: index + 1,
                  detail: details[index],
                ),
                if (index != details.length - 1) const ApDivider(),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

final class _TransparencyPrinciple extends StatelessWidget {
  const _TransparencyPrinciple({required this.number, required this.detail});

  final int number;
  final _DataTransparencyDetail detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: ApSpacing.cardSmall / 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: ApColorTokens.teal.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(ApRadius.input),
          ),
          child: SizedBox.square(
            dimension: ApComponentTokens.stateIconSize,
            child: Center(
              child: Text(
                number.toString().padLeft(2, '0'),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: ApColorTokens.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: ApSpacing.cardSmall),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                detail.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: ApColorTokens.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: ApSpacing.cardSmall / 4),
              Text(
                detail.message,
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

final class _TransparencyStatus extends StatelessWidget {
  const _TransparencyStatus({required this.visualState, required this.message});

  final _DataTransparencyVisualState visualState;
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: message,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (visualState == _DataTransparencyVisualState.loading)
            ApCircularProgress(semanticLabel: message)
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: _toneColor(visualState).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: ApComponentTokens.progressSize * 1.4,
                child: Icon(
                  _stateIcon(visualState),
                  size: ApComponentTokens.progressSize,
                  color: _toneColor(visualState),
                ),
              ),
            ),
          const SizedBox(width: ApSpacing.cardSmall / 2),
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: ApColorTokens.softInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

final class _TransparentDataMap extends StatelessWidget {
  const _TransparentDataMap({
    required this.visualState,
    required this.semanticLabel,
    required this.coreTitle,
    required this.coreMessage,
    required this.nodePurpose,
    required this.nodeMinimum,
    required this.nodeReview,
    required this.compact,
    required this.largeText,
  });

  final _DataTransparencyVisualState visualState;
  final String semanticLabel;
  final String coreTitle;
  final String coreMessage;
  final String nodePurpose;
  final String nodeMinimum;
  final String nodeReview;
  final bool compact;
  final bool largeText;

  @override
  Widget build(BuildContext context) {
    final double height = largeText
        ? 152
        : compact
        ? 196
        : 252;
    final bool reduced =
        visualState == _DataTransparencyVisualState.reducedMotion ||
        MediaQuery.disableAnimationsOf(context);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double coreSize = math.min(
                  constraints.maxWidth * (largeText ? 0.27 : 0.31),
                  largeText ? 104 : 140,
                );
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _TransparentDataMapPainter(
                          visualState: visualState,
                          reduced: reduced,
                        ),
                      ),
                    ),
                    Align(
                      alignment: largeText
                          ? const Alignment(-0.92, -0.54)
                          : const Alignment(-0.94, -0.42),
                      child: _MapNode(number: '01', label: nodePurpose),
                    ),
                    Align(
                      alignment: largeText
                          ? const Alignment(0.92, -0.64)
                          : const Alignment(0.92, -0.58),
                      child: _MapNode(number: '02', label: nodeMinimum),
                    ),
                    Align(
                      alignment: const Alignment(0.72, 0.72),
                      child: _MapNode(number: '03', label: nodeReview),
                    ),
                    _MapCore(
                      size: coreSize,
                      title: coreTitle,
                      message: coreMessage,
                      visualState: visualState,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _MapCore extends StatelessWidget {
  const _MapCore({
    required this.size,
    required this.title,
    required this.message,
    required this.visualState,
  });

  final double size;
  final String title;
  final String message;
  final _DataTransparencyVisualState visualState;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * 0.3),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: _coreColors(visualState),
      ),
      border: Border.all(color: Colors.white.withValues(alpha: 0.48)),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: _toneColor(visualState).withValues(alpha: 0.22),
          blurRadius: ApSpacing.groupLarge,
          offset: const Offset(0, ApSpacing.cardSmall),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.all(size * 0.08),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.23),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(size * 0.1),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: size * 0.34,
                  height: size * 0.34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.38),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: size * 0.13,
                      height: size * 0.13,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: ApColorTokens.teal.withValues(alpha: 0.28),
                            spreadRadius: ApSpacing.cardSmall / 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: ApSpacing.cardSmall / 3),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

final class _MapNode extends StatelessWidget {
  const _MapNode({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ApColorTokens.surface.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(ApRadius.input),
      border: Border.all(color: ApColorTokens.border),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: ApColorTokens.ink.withValues(alpha: 0.08),
          blurRadius: ApSpacing.cardSmall,
          offset: const Offset(0, ApSpacing.cardSmall / 2),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ApSpacing.cardSmall / 2,
        vertical: ApSpacing.cardSmall / 3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            number,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ApColorTokens.teal,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: ApColorTokens.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

final class _TransparentDataMapPainter extends CustomPainter {
  const _TransparentDataMapPainter({
    required this.visualState,
    required this.reduced,
  });

  final _DataTransparencyVisualState visualState;
  final bool reduced;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final Color tone = _toneColor(visualState);
    final Paint orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = visualState == _DataTransparencyVisualState.success
          ? 2
          : 1
      ..color = tone.withValues(alpha: 0.28);
    final Rect outer = Rect.fromCenter(
      center: center,
      width: size.width * 0.76,
      height: size.height * 0.52,
    );
    final Rect inner = Rect.fromCenter(
      center: center,
      width: size.height * 0.82,
      height: size.height * 0.82,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(
      visualState == _DataTransparencyVisualState.blocking
          ? math.pi / 4
          : -math.pi / 22,
    );
    canvas.translate(-center.dx, -center.dy);
    if (visualState == _DataTransparencyVisualState.blocking) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: size.height * 0.78,
            height: size.height * 0.78,
          ),
          Radius.circular(ApRadius.stage),
        ),
        orbit,
      );
    } else {
      canvas.drawOval(outer, orbit);
    }
    canvas.restore();
    canvas.drawOval(
      inner,
      orbit..color = ApColorTokens.blue.withValues(alpha: 0.2),
    );

    if (reduced) {
      return;
    }

    final Paint link = Paint()
      ..strokeWidth = 1
      ..color = tone.withValues(alpha: 0.34);
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.34),
      Offset(size.width * 0.42, size.height * 0.46),
      link,
    );
    canvas.drawLine(
      Offset(size.width * 0.8, size.height * 0.28),
      Offset(size.width * 0.58, size.height * 0.44),
      link,
    );
    canvas.drawLine(
      Offset(size.width * 0.74, size.height * 0.78),
      Offset(size.width * 0.58, size.height * 0.58),
      link,
    );
    final Paint spark = Paint()..color = ApColorTokens.orange;
    canvas.save();
    canvas.translate(size.width * 0.82, size.height * 0.12);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: ApSpacing.cardSmall / 2,
        height: ApSpacing.cardSmall / 2,
      ),
      spark,
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.76),
      ApSpacing.cardSmall / 5,
      Paint()..color = ApColorTokens.purple,
    );
  }

  @override
  bool shouldRepaint(_TransparentDataMapPainter oldDelegate) =>
      oldDelegate.visualState != visualState || oldDelegate.reduced != reduced;
}

enum _DataTransparencyVisualState {
  initial,
  loading,
  success,
  recoverable,
  blocking,
  offline,
  expired,
  readOnly,
  confirmation,
  reducedMotion,
  largeText,
}

_DataTransparencyVisualState _resolveVisualState(
  BuildContext context,
  ApScreenState<DataTransparencyContent> state,
) {
  if (state case ApScreenInitial<DataTransparencyContent>()) {
    if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
      return _DataTransparencyVisualState.largeText;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      return _DataTransparencyVisualState.reducedMotion;
    }
  }
  return switch (state) {
    ApScreenInitial<DataTransparencyContent>() =>
      _DataTransparencyVisualState.initial,
    ApScreenLoading<DataTransparencyContent>() =>
      _DataTransparencyVisualState.loading,
    ApScreenContent<DataTransparencyContent>(value: DataTransparencyReady()) =>
      _DataTransparencyVisualState.success,
    ApScreenContent<DataTransparencyContent>(
      value: DataTransparencyConfirmation(),
    ) =>
      _DataTransparencyVisualState.confirmation,
    ApScreenRecoverableError<DataTransparencyContent>() =>
      _DataTransparencyVisualState.recoverable,
    ApScreenBlockingError<DataTransparencyContent>() =>
      _DataTransparencyVisualState.blocking,
    ApScreenOfflineWithCache<DataTransparencyContent>() ||
    ApScreenOfflineWithoutCache<DataTransparencyContent>() =>
      _DataTransparencyVisualState.offline,
    ApScreenSessionExpired<DataTransparencyContent>() =>
      _DataTransparencyVisualState.expired,
    ApScreenReadOnly<DataTransparencyContent>() =>
      _DataTransparencyVisualState.readOnly,
    ApScreenEmpty<DataTransparencyContent>() ||
    ApScreenPermissionRequired<DataTransparencyContent>() ||
    ApScreenPermissionDenied<DataTransparencyContent>() =>
      _DataTransparencyVisualState.blocking,
  };
}

final class _DataTransparencyCopy {
  const _DataTransparencyCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.details,
    required this.status,
    required this.primary,
    required this.secondary,
    required this.footnote,
  });

  final String overline;
  final String title;
  final String message;
  final List<_DataTransparencyDetail> details;
  final String status;
  final String primary;
  final String secondary;
  final String footnote;
}

final class _DataTransparencyDetail {
  const _DataTransparencyDetail({required this.title, required this.message});

  final String title;
  final String message;
}

_DataTransparencyCopy _copyFor(
  AppLocalizations copy,
  _DataTransparencyVisualState state,
) {
  final List<_DataTransparencyDetail> principles = <_DataTransparencyDetail>[
    _DataTransparencyDetail(
      title: copy.dataTransparencyPrincipleOneTitle,
      message: state == _DataTransparencyVisualState.largeText
          ? copy.dataTransparencyLargePrincipleOneMessage
          : copy.dataTransparencyPrincipleOneMessage,
    ),
    _DataTransparencyDetail(
      title: copy.dataTransparencyPrincipleTwoTitle,
      message: state == _DataTransparencyVisualState.largeText
          ? copy.dataTransparencyLargePrincipleTwoMessage
          : copy.dataTransparencyPrincipleTwoMessage,
    ),
    _DataTransparencyDetail(
      title: copy.dataTransparencyPrincipleThreeTitle,
      message: state == _DataTransparencyVisualState.largeText
          ? copy.dataTransparencyLargePrincipleThreeMessage
          : copy.dataTransparencyPrincipleThreeMessage,
    ),
  ];
  List<_DataTransparencyDetail> details(
    String oneTitle,
    String oneMessage,
    String twoTitle,
    String twoMessage,
    String threeTitle,
    String threeMessage,
  ) => <_DataTransparencyDetail>[
    _DataTransparencyDetail(title: oneTitle, message: oneMessage),
    _DataTransparencyDetail(title: twoTitle, message: twoMessage),
    _DataTransparencyDetail(title: threeTitle, message: threeMessage),
  ];

  return switch (state) {
    _DataTransparencyVisualState.initial => _DataTransparencyCopy(
      overline: copy.dataTransparencyDefaultOverline,
      title: copy.dataTransparencyDefaultTitle,
      message: copy.dataTransparencyDefaultMessage,
      details: principles,
      status: copy.dataTransparencyDefaultStatus,
      primary: copy.dataTransparencyDefaultAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyDefaultFootnote,
    ),
    _DataTransparencyVisualState.loading => _DataTransparencyCopy(
      overline: copy.dataTransparencyLoadingOverline,
      title: copy.dataTransparencyLoadingTitle,
      message: copy.dataTransparencyLoadingMessage,
      details: details(
        copy.dataTransparencyLoadingDetailOneTitle,
        copy.dataTransparencyLoadingDetailOneMessage,
        copy.dataTransparencyLoadingDetailTwoTitle,
        copy.dataTransparencyLoadingDetailTwoMessage,
        copy.dataTransparencyLoadingDetailThreeTitle,
        copy.dataTransparencyLoadingDetailThreeMessage,
      ),
      status: copy.dataTransparencyLoadingStatus,
      primary: copy.dataTransparencyLoadingAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyLoadingFootnote,
    ),
    _DataTransparencyVisualState.success => _DataTransparencyCopy(
      overline: copy.dataTransparencySuccessOverline,
      title: copy.dataTransparencySuccessTitle,
      message: copy.dataTransparencySuccessMessage,
      details: principles,
      status: copy.dataTransparencySuccessStatus,
      primary: copy.dataTransparencyDefaultAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencySuccessFootnote,
    ),
    _DataTransparencyVisualState.recoverable => _DataTransparencyCopy(
      overline: copy.dataTransparencyRecoverableOverline,
      title: copy.dataTransparencyRecoverableTitle,
      message: copy.dataTransparencyRecoverableMessage,
      details: details(
        copy.dataTransparencyRecoverableDetailOneTitle,
        copy.dataTransparencyRecoverableDetailOneMessage,
        copy.dataTransparencyRecoverableDetailTwoTitle,
        copy.dataTransparencyRecoverableDetailTwoMessage,
        copy.dataTransparencyRecoverableDetailThreeTitle,
        copy.dataTransparencyRecoverableDetailThreeMessage,
      ),
      status: copy.dataTransparencyRecoverableStatus,
      primary: copy.dataTransparencyRecoverableAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyRecoverableFootnote,
    ),
    _DataTransparencyVisualState.blocking => _DataTransparencyCopy(
      overline: copy.dataTransparencyBlockingOverline,
      title: copy.dataTransparencyBlockingTitle,
      message: copy.dataTransparencyBlockingMessage,
      details: details(
        copy.dataTransparencyBlockingDetailOneTitle,
        copy.dataTransparencyBlockingDetailOneMessage,
        copy.dataTransparencyBlockingDetailTwoTitle,
        copy.dataTransparencyBlockingDetailTwoMessage,
        copy.dataTransparencyBlockingDetailThreeTitle,
        copy.dataTransparencyBlockingDetailThreeMessage,
      ),
      status: copy.dataTransparencyBlockingStatus,
      primary: copy.backAction,
      secondary: copy.dataTransparencyHelpAction,
      footnote: copy.dataTransparencyBlockingFootnote,
    ),
    _DataTransparencyVisualState.offline => _DataTransparencyCopy(
      overline: copy.dataTransparencyOfflineOverline,
      title: copy.dataTransparencyOfflineTitle,
      message: copy.dataTransparencyOfflineMessage,
      details: details(
        copy.dataTransparencyOfflineDetailOneTitle,
        copy.dataTransparencyOfflineDetailOneMessage,
        copy.dataTransparencyOfflineDetailTwoTitle,
        copy.dataTransparencyOfflineDetailTwoMessage,
        copy.dataTransparencyOfflineDetailThreeTitle,
        copy.dataTransparencyOfflineDetailThreeMessage,
      ),
      status: copy.dataTransparencyOfflineStatus,
      primary: copy.dataTransparencyOfflineAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyOfflineFootnote,
    ),
    _DataTransparencyVisualState.expired => _DataTransparencyCopy(
      overline: copy.dataTransparencyExpiredOverline,
      title: copy.dataTransparencyExpiredTitle,
      message: copy.dataTransparencyExpiredMessage,
      details: details(
        copy.dataTransparencyExpiredDetailOneTitle,
        copy.dataTransparencyExpiredDetailOneMessage,
        copy.dataTransparencyExpiredDetailTwoTitle,
        copy.dataTransparencyExpiredDetailTwoMessage,
        copy.dataTransparencyExpiredDetailThreeTitle,
        copy.dataTransparencyExpiredDetailThreeMessage,
      ),
      status: copy.dataTransparencyExpiredStatus,
      primary: copy.dataTransparencyExpiredAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyExpiredFootnote,
    ),
    _DataTransparencyVisualState.readOnly => _DataTransparencyCopy(
      overline: copy.dataTransparencyReadOnlyOverline,
      title: copy.dataTransparencyReadOnlyTitle,
      message: copy.dataTransparencyReadOnlyMessage,
      details: principles,
      status: copy.dataTransparencyReadOnlyStatus,
      primary: copy.dataTransparencyReadOnlyAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyReadOnlyFootnote,
    ),
    _DataTransparencyVisualState.confirmation => _DataTransparencyCopy(
      overline: copy.dataTransparencyConfirmationOverline,
      title: copy.dataTransparencyConfirmationTitle,
      message: copy.dataTransparencyConfirmationMessage,
      details: details(
        copy.dataTransparencyConfirmationDetailOneTitle,
        copy.dataTransparencyConfirmationDetailOneMessage,
        copy.dataTransparencyConfirmationDetailTwoTitle,
        copy.dataTransparencyConfirmationDetailTwoMessage,
        copy.dataTransparencyConfirmationDetailThreeTitle,
        copy.dataTransparencyConfirmationDetailThreeMessage,
      ),
      status: copy.dataTransparencyConfirmationStatus,
      primary: copy.dataTransparencyConfirmationAction,
      secondary: copy.dataTransparencyConfirmationStayAction,
      footnote: copy.dataTransparencyConfirmationFootnote,
    ),
    _DataTransparencyVisualState.reducedMotion => _DataTransparencyCopy(
      overline: copy.dataTransparencyDefaultOverline,
      title: copy.dataTransparencyDefaultTitle,
      message: copy.dataTransparencyReducedMotionMessage,
      details: principles,
      status: copy.dataTransparencyDefaultStatus,
      primary: copy.dataTransparencyDefaultAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyDefaultFootnote,
    ),
    _DataTransparencyVisualState.largeText => _DataTransparencyCopy(
      overline: copy.dataTransparencyDefaultOverline,
      title: copy.dataTransparencyLargeTitle,
      message: copy.dataTransparencyLargeMessage,
      details: principles,
      status: copy.dataTransparencyDefaultStatus,
      primary: copy.dataTransparencyDefaultAction,
      secondary: copy.backAction,
      footnote: copy.dataTransparencyLargeFootnote,
    ),
  };
}

Color _toneColor(_DataTransparencyVisualState state) => switch (state) {
  _DataTransparencyVisualState.initial ||
  _DataTransparencyVisualState.success ||
  _DataTransparencyVisualState.confirmation ||
  _DataTransparencyVisualState.reducedMotion ||
  _DataTransparencyVisualState.largeText => ApColorTokens.teal,
  _DataTransparencyVisualState.loading ||
  _DataTransparencyVisualState.readOnly => ApColorTokens.navy,
  _DataTransparencyVisualState.recoverable ||
  _DataTransparencyVisualState.offline => ApColorTokens.orange,
  _DataTransparencyVisualState.blocking ||
  _DataTransparencyVisualState.expired => ApColorTokens.coral,
};

List<Color> _coreColors(_DataTransparencyVisualState state) => switch (state) {
  _DataTransparencyVisualState.success ||
  _DataTransparencyVisualState.confirmation => <Color>[
    ApColorTokens.navy,
    ApColorTokens.teal,
  ],
  _DataTransparencyVisualState.recoverable ||
  _DataTransparencyVisualState.offline => <Color>[
    ApColorTokens.navy,
    ApColorTokens.orange,
  ],
  _DataTransparencyVisualState.blocking ||
  _DataTransparencyVisualState.expired => <Color>[
    ApColorTokens.softInk,
    ApColorTokens.navy,
  ],
  _DataTransparencyVisualState.loading ||
  _DataTransparencyVisualState.readOnly => <Color>[
    ApColorTokens.softInk,
    ApColorTokens.navy,
  ],
  _DataTransparencyVisualState.initial ||
  _DataTransparencyVisualState.reducedMotion ||
  _DataTransparencyVisualState.largeText => <Color>[
    ApColorTokens.navy,
    ApColorTokens.blue,
  ],
};

IconData _stateIcon(_DataTransparencyVisualState state) => switch (state) {
  _DataTransparencyVisualState.initial ||
  _DataTransparencyVisualState.success ||
  _DataTransparencyVisualState.reducedMotion ||
  _DataTransparencyVisualState.largeText => Icons.check_rounded,
  _DataTransparencyVisualState.loading => Icons.hourglass_top_rounded,
  _DataTransparencyVisualState.recoverable => Icons.refresh_rounded,
  _DataTransparencyVisualState.blocking => Icons.priority_high_rounded,
  _DataTransparencyVisualState.offline => Icons.cloud_off_outlined,
  _DataTransparencyVisualState.expired => Icons.schedule_rounded,
  _DataTransparencyVisualState.readOnly => Icons.info_outline_rounded,
  _DataTransparencyVisualState.confirmation => Icons.arrow_forward_rounded,
};
