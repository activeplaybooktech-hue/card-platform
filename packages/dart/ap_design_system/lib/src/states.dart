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
  });

  final ApScreenState<T> state;
  final ApStateCopy copy;
  final Widget Function(BuildContext context, T value) contentBuilder;
  final WidgetBuilder? initialBuilder;
  final VoidCallback? onRetry;
  final VoidCallback? onRequestPermission;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) => switch (state) {
    ApScreenInitial<T>() =>
      initialBuilder?.call(context) ?? const SizedBox.shrink(),
    ApScreenLoading<T>() => ApLoadingState(semanticLabel: copy.loading),
    ApScreenContent<T>(:final value) => contentBuilder(context, value),
    ApScreenEmpty<T>() => ApEmptyState(
      title: copy.emptyTitle,
      message: copy.emptyMessage,
      semanticLabel: '${copy.emptyTitle}. ${copy.emptyMessage}',
    ),
    ApScreenOfflineWithCache<T>(:final value) => Column(
      children: <Widget>[
        ApOfflineBanner(
          message: copy.offlineWithCache,
          semanticLabel: copy.offlineWithCache,
        ),
        Expanded(child: contentBuilder(context, value)),
      ],
    ),
    ApScreenOfflineWithoutCache<T>() => ApOfflineState(
      title: copy.offlineWithoutCacheTitle,
      message: copy.offlineWithoutCacheMessage,
      semanticLabel:
          '${copy.offlineWithoutCacheTitle}. '
          '${copy.offlineWithoutCacheMessage}',
      action: ApPrimaryButton(label: copy.retryAction, onPressed: onRetry),
    ),
    ApScreenRecoverableError<T>() => ApRecoverableErrorState(
      title: copy.recoverableErrorTitle,
      message: copy.recoverableErrorMessage,
      semanticLabel:
          '${copy.recoverableErrorTitle}. ${copy.recoverableErrorMessage}',
      action: ApPrimaryButton(label: copy.retryAction, onPressed: onRetry),
    ),
    ApScreenBlockingError<T>() => ApBlockingErrorState(
      title: copy.blockingErrorTitle,
      message: copy.blockingErrorMessage,
      semanticLabel: '${copy.blockingErrorTitle}. ${copy.blockingErrorMessage}',
    ),
    ApScreenPermissionRequired<T>() => ApPermissionState(
      title: copy.permissionRequiredTitle,
      message: copy.permissionRequiredMessage,
      semanticLabel:
          '${copy.permissionRequiredTitle}. ${copy.permissionRequiredMessage}',
      action: ApPrimaryButton(
        label: copy.permissionAction,
        onPressed: onRequestPermission,
      ),
    ),
    ApScreenPermissionDenied<T>() => ApPermissionState(
      title: copy.permissionDeniedTitle,
      message: copy.permissionDeniedMessage,
      semanticLabel:
          '${copy.permissionDeniedTitle}. ${copy.permissionDeniedMessage}',
    ),
    ApScreenSessionExpired<T>() => ApSessionExpiredState(
      title: copy.sessionExpiredTitle,
      message: copy.sessionExpiredMessage,
      semanticLabel:
          '${copy.sessionExpiredTitle}. ${copy.sessionExpiredMessage}',
      action: ApPrimaryButton(label: copy.signInAction, onPressed: onSignIn),
    ),
    ApScreenReadOnly<T>(:final value) => Column(
      children: <Widget>[
        ApReadOnlyState(
          title: copy.readOnlyTitle,
          message: copy.readOnlyMessage,
          semanticLabel: '${copy.readOnlyTitle}. ${copy.readOnlyMessage}',
        ),
        if (value != null) Expanded(child: contentBuilder(context, value)),
      ],
    ),
  };
}
