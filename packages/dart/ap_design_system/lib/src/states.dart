import 'package:ap_foundation/ap_foundation.dart';
import 'package:flutter/material.dart';

import 'actions.dart';
import 'feedback.dart';
import 'foundations.dart';
import 'layout.dart';
import 'tokens.dart';

final class ApStateCopy {
  const ApStateCopy({
    required this.loading,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.offlineWithCache,
    required this.offlineWithoutCacheTitle,
    required this.offlineWithoutCacheMessage,
    required this.recoverableErrorTitle,
    required this.recoverableErrorMessage,
    required this.blockingErrorTitle,
    required this.blockingErrorMessage,
    required this.permissionRequiredTitle,
    required this.permissionRequiredMessage,
    required this.permissionDeniedTitle,
    required this.permissionDeniedMessage,
    required this.sessionExpiredTitle,
    required this.sessionExpiredMessage,
    required this.readOnlyTitle,
    required this.readOnlyMessage,
    required this.retryAction,
    required this.permissionAction,
    required this.signInAction,
  });

  final String loading;
  final String emptyTitle;
  final String emptyMessage;
  final String offlineWithCache;
  final String offlineWithoutCacheTitle;
  final String offlineWithoutCacheMessage;
  final String recoverableErrorTitle;
  final String recoverableErrorMessage;
  final String blockingErrorTitle;
  final String blockingErrorMessage;
  final String permissionRequiredTitle;
  final String permissionRequiredMessage;
  final String permissionDeniedTitle;
  final String permissionDeniedMessage;
  final String sessionExpiredTitle;
  final String sessionExpiredMessage;
  final String readOnlyTitle;
  final String readOnlyMessage;
  final String retryAction;
  final String permissionAction;
  final String signInAction;
}

class _ApStatePanel extends StatelessWidget {
  const _ApStatePanel({
    required this.title,
    required this.message,
    required this.semanticLabel,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final String semanticLabel;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: semanticLabel,
    child: ExcludeSemantics(
      child: ApCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon case final IconData value)
              Icon(value, size: ApComponentTokens.stateIconSize),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: ApSpacing.cardSmall),
            Text(message, textAlign: TextAlign.center),
            if (action case final Widget value) ...<Widget>[
              const SizedBox(height: ApSpacing.ctaGap),
              value,
            ],
          ],
        ),
      ),
    ),
  );
}

final class ApLoadingState extends StatelessWidget {
  const ApLoadingState({required this.semanticLabel, super.key});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) =>
      Center(child: ApCircularProgress(semanticLabel: semanticLabel));
}

final class ApEmptyState extends _ApStatePanel {
  const ApEmptyState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.action,
    super.key,
  });
}

final class ApRecoverableErrorState extends _ApStatePanel {
  const ApRecoverableErrorState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.action,
    super.key,
  }) : super(icon: ApIcons.warning);
}

final class ApBlockingErrorState extends _ApStatePanel {
  const ApBlockingErrorState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.key,
  }) : super(icon: ApIcons.warning);
}

final class ApOfflineState extends _ApStatePanel {
  const ApOfflineState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.action,
    super.key,
  }) : super(icon: ApIcons.offline);
}

final class ApPermissionState extends _ApStatePanel {
  const ApPermissionState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.action,
    super.key,
  }) : super(icon: ApIcons.permission);
}

final class ApSessionExpiredState extends _ApStatePanel {
  const ApSessionExpiredState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.action,
    super.key,
  }) : super(icon: ApIcons.permission);
}

final class ApReadOnlyState extends _ApStatePanel {
  const ApReadOnlyState({
    required super.title,
    required super.message,
    required super.semanticLabel,
    super.key,
  }) : super(icon: ApIcons.information);
}

final class ApParentGate extends StatelessWidget {
  const ApParentGate({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onContinue,
    super.key,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) => ApPermissionState(
    title: title,
    message: message,
    semanticLabel: '$title. $message',
    action: ApPrimaryButton(label: actionLabel, onPressed: onContinue),
  );
}

final class _ApStateWithContent extends StatelessWidget {
  const _ApStateWithContent({required this.header, required this.content});

  final Widget header;
  final Widget content;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final bool boundedHeight = constraints.hasBoundedHeight;
      return Column(
        mainAxisSize: boundedHeight ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          header,
          if (boundedHeight) Expanded(child: content) else content,
        ],
      );
    },
  );
}

final class ApStateView<T> extends StatelessWidget {
  const ApStateView({
    required this.state,
    required this.copy,
    required this.contentBuilder,
    this.initialBuilder,
    this.onRetry,
    this.onRequestPermission,
    this.onSignIn,
    super.key,
  }) : customBuilder = null;

  const ApStateView.custom({
    required this.state,
    required this.customBuilder,
    super.key,
  }) : copy = null,
       contentBuilder = null,
       initialBuilder = null,
       onRetry = null,
       onRequestPermission = null,
       onSignIn = null;

  final ApScreenState<T> state;
  final ApStateCopy? copy;
  final Widget Function(BuildContext context, T value)? contentBuilder;
  final WidgetBuilder? initialBuilder;
  final VoidCallback? onRetry;
  final VoidCallback? onRequestPermission;
  final VoidCallback? onSignIn;
  final Widget Function(BuildContext context, ApScreenState<T> state)?
  customBuilder;

  @override
  Widget build(BuildContext context) {
    final Widget Function(BuildContext, ApScreenState<T>)? custom =
        customBuilder;
    if (custom != null) {
      return custom(context, state);
    }

    final ApStateCopy resolvedCopy = copy!;
    final Widget Function(BuildContext, T) resolvedContentBuilder =
        contentBuilder!;
    return switch (state) {
      ApScreenInitial<T>() =>
        initialBuilder?.call(context) ?? const SizedBox.shrink(),
      ApScreenLoading<T>() => ApLoadingState(
        semanticLabel: resolvedCopy.loading,
      ),
      ApScreenContent<T>(:final value) => resolvedContentBuilder(
        context,
        value,
      ),
      ApScreenEmpty<T>() => ApEmptyState(
        title: resolvedCopy.emptyTitle,
        message: resolvedCopy.emptyMessage,
        semanticLabel:
            '${resolvedCopy.emptyTitle}. ${resolvedCopy.emptyMessage}',
      ),
      ApScreenOfflineWithCache<T>(:final value) => _ApStateWithContent(
        header: ApOfflineBanner(
          message: resolvedCopy.offlineWithCache,
          semanticLabel: resolvedCopy.offlineWithCache,
        ),
        content: resolvedContentBuilder(context, value),
      ),
      ApScreenOfflineWithoutCache<T>() => ApOfflineState(
        title: resolvedCopy.offlineWithoutCacheTitle,
        message: resolvedCopy.offlineWithoutCacheMessage,
        semanticLabel:
            '${resolvedCopy.offlineWithoutCacheTitle}. '
            '${resolvedCopy.offlineWithoutCacheMessage}',
        action: ApPrimaryButton(
          label: resolvedCopy.retryAction,
          onPressed: onRetry,
        ),
      ),
      ApScreenRecoverableError<T>() => ApRecoverableErrorState(
        title: resolvedCopy.recoverableErrorTitle,
        message: resolvedCopy.recoverableErrorMessage,
        semanticLabel:
            '${resolvedCopy.recoverableErrorTitle}. '
            '${resolvedCopy.recoverableErrorMessage}',
        action: ApPrimaryButton(
          label: resolvedCopy.retryAction,
          onPressed: onRetry,
        ),
      ),
      ApScreenBlockingError<T>() => ApBlockingErrorState(
        title: resolvedCopy.blockingErrorTitle,
        message: resolvedCopy.blockingErrorMessage,
        semanticLabel:
            '${resolvedCopy.blockingErrorTitle}. '
            '${resolvedCopy.blockingErrorMessage}',
      ),
      ApScreenPermissionRequired<T>() => ApPermissionState(
        title: resolvedCopy.permissionRequiredTitle,
        message: resolvedCopy.permissionRequiredMessage,
        semanticLabel:
            '${resolvedCopy.permissionRequiredTitle}. '
            '${resolvedCopy.permissionRequiredMessage}',
        action: ApPrimaryButton(
          label: resolvedCopy.permissionAction,
          onPressed: onRequestPermission,
        ),
      ),
      ApScreenPermissionDenied<T>() => ApPermissionState(
        title: resolvedCopy.permissionDeniedTitle,
        message: resolvedCopy.permissionDeniedMessage,
        semanticLabel:
            '${resolvedCopy.permissionDeniedTitle}. '
            '${resolvedCopy.permissionDeniedMessage}',
      ),
      ApScreenSessionExpired<T>() => ApSessionExpiredState(
        title: resolvedCopy.sessionExpiredTitle,
        message: resolvedCopy.sessionExpiredMessage,
        semanticLabel:
            '${resolvedCopy.sessionExpiredTitle}. '
            '${resolvedCopy.sessionExpiredMessage}',
        action: ApPrimaryButton(
          label: resolvedCopy.signInAction,
          onPressed: onSignIn,
        ),
      ),
      ApScreenReadOnly<T>(:final value) => _ApStateWithContent(
        header: ApReadOnlyState(
          title: resolvedCopy.readOnlyTitle,
          message: resolvedCopy.readOnlyMessage,
          semanticLabel:
              '${resolvedCopy.readOnlyTitle}. ${resolvedCopy.readOnlyMessage}',
        ),
        content: value == null
            ? const SizedBox.shrink()
            : resolvedContentBuilder(context, value),
      ),
    };
  }
}
