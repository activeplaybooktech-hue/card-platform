import 'dart:async';

import 'package:ap_design_system/ap_design_system.dart';
import 'package:ap_foundation/ap_foundation.dart';
import 'package:ap_motion/ap_motion.dart';
import 'package:family_mobile/features/identity/app_settings/application/app_settings_controller.dart';
import 'package:family_mobile/features/identity/app_settings/domain/app_settings.dart';
import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onOpenDeviceSettings,
    required this.onCompleted,
    super.key,
  });

  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenDeviceSettings;
  final VoidCallback? onCompleted;

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

final class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final AppSettingsController controller = ref.read(
        appSettingsControllerProvider.notifier,
      );
      controller.begin();
      unawaited(controller.load());
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppSettingsModel model = ref.watch(appSettingsControllerProvider);
    final AppSettingsController controller = ref.read(
      appSettingsControllerProvider.notifier,
    );
    return AppSettingsView(
      model: model,
      onBack: widget.onBack,
      onHelp: widget.onHelp,
      onSignIn: widget.onSignIn,
      onOpenDeviceSettings: widget.onOpenDeviceSettings,
      onCompleted: widget.onCompleted,
      onRetry: () => unawaited(controller.retry()),
      onTextSizeChanged: controller.updateTextSize,
      onReduceMotionChanged: controller.updateReduceMotion,
      onCaptionsChanged: controller.updateCaptions,
      onLanguageChanged: controller.updateLanguage,
      onDataSaverChanged: controller.updateDataSaver,
      onDeviceNotificationsChanged: controller.updateDeviceNotifications,
      onRestoreDefaults: controller.restoreDefaults,
      onReviewSave: controller.reviewSave,
      onCancelReview: controller.cancelReview,
      onRequestNotificationPermission: () =>
          unawaited(controller.requestNotificationPermission()),
      onSave: () => unawaited(controller.save()),
    );
  }
}

enum AppSettingsVisualState {
  defaultView,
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
  reducedMotion,
  largeText,
}

final class AppSettingsView extends StatelessWidget {
  const AppSettingsView({
    required this.model,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onOpenDeviceSettings,
    required this.onCompleted,
    required this.onRetry,
    required this.onTextSizeChanged,
    required this.onReduceMotionChanged,
    required this.onCaptionsChanged,
    required this.onLanguageChanged,
    required this.onDataSaverChanged,
    required this.onDeviceNotificationsChanged,
    required this.onRestoreDefaults,
    required this.onReviewSave,
    required this.onCancelReview,
    required this.onRequestNotificationPermission,
    required this.onSave,
    this.forcedVisualState,
    super.key,
  });

  final AppSettingsModel model;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenDeviceSettings;
  final VoidCallback? onCompleted;
  final VoidCallback? onRetry;
  final ValueChanged<AppTextSizePreference>? onTextSizeChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onCaptionsChanged;
  final ValueChanged<AppLanguagePreference>? onLanguageChanged;
  final ValueChanged<bool>? onDataSaverChanged;
  final ValueChanged<bool>? onDeviceNotificationsChanged;
  final VoidCallback? onRestoreDefaults;
  final VoidCallback? onReviewSave;
  final VoidCallback? onCancelReview;
  final VoidCallback? onRequestNotificationPermission;
  final VoidCallback? onSave;
  final AppSettingsVisualState? forcedVisualState;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final AppSettingsVisualState visualState =
        forcedVisualState ?? resolveAppSettingsVisualState(context, model);
    return ApTrustIdentityShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ApTrustSettingsHeader(
            backSemanticLabel: copy.appSettingsBackLabel,
            logoSemanticLabel: copy.logoSemanticLabel,
            helpLabel: copy.appSettingsHelpAction,
            onBack: onBack,
            onHelp: onHelp,
          ),
          const SizedBox(height: ApSpacing.groupLarge),
          ApStateView<AppSettingsSnapshot>.custom(
            state: model.screenState,
            customBuilder:
                (
                  BuildContext context,
                  ApScreenState<AppSettingsSnapshot> state,
                ) => ApStateTransition(
                  duration: ApMotionTokens.component,
                  child: _AppSettingsBody(
                    key: ValueKey<String>(visualState.name),
                    model: model,
                    visualState: visualState,
                    onBack: onBack,
                    onHelp: onHelp,
                    onSignIn: onSignIn,
                    onOpenDeviceSettings: onOpenDeviceSettings,
                    onCompleted: onCompleted,
                    onRetry: onRetry,
                    onTextSizeChanged: onTextSizeChanged,
                    onReduceMotionChanged: onReduceMotionChanged,
                    onCaptionsChanged: onCaptionsChanged,
                    onLanguageChanged: onLanguageChanged,
                    onDataSaverChanged: onDataSaverChanged,
                    onDeviceNotificationsChanged: onDeviceNotificationsChanged,
                    onRestoreDefaults: onRestoreDefaults,
                    onReviewSave: onReviewSave,
                    onCancelReview: onCancelReview,
                    onRequestNotificationPermission:
                        onRequestNotificationPermission,
                    onSave: onSave,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

final class _AppSettingsBody extends StatelessWidget {
  const _AppSettingsBody({
    required this.model,
    required this.visualState,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onOpenDeviceSettings,
    required this.onCompleted,
    required this.onRetry,
    required this.onTextSizeChanged,
    required this.onReduceMotionChanged,
    required this.onCaptionsChanged,
    required this.onLanguageChanged,
    required this.onDataSaverChanged,
    required this.onDeviceNotificationsChanged,
    required this.onRestoreDefaults,
    required this.onReviewSave,
    required this.onCancelReview,
    required this.onRequestNotificationPermission,
    required this.onSave,
    super.key,
  });

  final AppSettingsModel model;
  final AppSettingsVisualState visualState;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenDeviceSettings;
  final VoidCallback? onCompleted;
  final VoidCallback? onRetry;
  final ValueChanged<AppTextSizePreference>? onTextSizeChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onCaptionsChanged;
  final ValueChanged<AppLanguagePreference>? onLanguageChanged;
  final ValueChanged<bool>? onDataSaverChanged;
  final ValueChanged<bool>? onDeviceNotificationsChanged;
  final VoidCallback? onRestoreDefaults;
  final VoidCallback? onReviewSave;
  final VoidCallback? onCancelReview;
  final VoidCallback? onRequestNotificationPermission;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final _AppSettingsCopy stateCopy = _copyFor(copy, visualState);
    final bool showControls =
        visualState == AppSettingsVisualState.defaultView ||
        visualState == AppSettingsVisualState.reducedMotion ||
        visualState == AppSettingsVisualState.largeText ||
        visualState == AppSettingsVisualState.readOnly;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _SettingsIntro(copy: stateCopy),
        const SizedBox(height: ApSpacing.groupLarge),
        if (showControls)
          _SettingsGroups(
            model: model,
            readOnly: visualState == AppSettingsVisualState.readOnly,
            onTextSizeChanged: onTextSizeChanged,
            onReduceMotionChanged: onReduceMotionChanged,
            onCaptionsChanged: onCaptionsChanged,
            onLanguageChanged: onLanguageChanged,
            onDataSaverChanged: onDataSaverChanged,
            onDeviceNotificationsChanged: onDeviceNotificationsChanged,
          )
        else
          _SettingsStateCard(
            model: model,
            visualState: visualState,
            copy: stateCopy,
          ),
        const SizedBox(height: ApSpacing.groupLarge),
        _SettingsNotice(
          message: _noticeFor(copy, visualState),
          success: visualState == AppSettingsVisualState.success,
        ),
        const SizedBox(height: ApSpacing.groupLarge),
        _SettingsActions(
          model: model,
          visualState: visualState,
          onBack: onBack,
          onHelp: onHelp,
          onSignIn: onSignIn,
          onOpenDeviceSettings: onOpenDeviceSettings,
          onCompleted: onCompleted,
          onRetry: onRetry,
          onRestoreDefaults: onRestoreDefaults,
          onReviewSave: onReviewSave,
          onCancelReview: onCancelReview,
          onRequestNotificationPermission: onRequestNotificationPermission,
          onSave: onSave,
        ),
      ],
    );
  }
}

final class _SettingsIntro extends StatelessWidget {
  const _SettingsIntro({required this.copy});

  final _AppSettingsCopy copy;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ApLayoutTokens.readableMaxWidth,
      ),
      child: Column(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: ApColorTokens.teal.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: ApColorTokens.teal.withValues(alpha: 0.22),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(ApSpacing.cardLarge),
              child: Icon(
                Icons.tune_rounded,
                size: ApComponentTokens.stateIconSize,
                color: ApColorTokens.navy,
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.groupSmall),
          Text(
            copy.overline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: ApColorTokens.teal,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: ApSpacing.ctaGap),
          Semantics(
            header: true,
            child: Text(
              copy.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: ApColorTokens.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: ApSpacing.ctaGap),
          Text(
            copy.message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: ApColorTokens.softInk),
          ),
        ],
      ),
    ),
  );
}

final class _SettingsGroups extends StatelessWidget {
  const _SettingsGroups({
    required this.model,
    required this.readOnly,
    required this.onTextSizeChanged,
    required this.onReduceMotionChanged,
    required this.onCaptionsChanged,
    required this.onLanguageChanged,
    required this.onDataSaverChanged,
    required this.onDeviceNotificationsChanged,
  });

  final AppSettingsModel model;
  final bool readOnly;
  final ValueChanged<AppTextSizePreference>? onTextSizeChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onCaptionsChanged;
  final ValueChanged<AppLanguagePreference>? onLanguageChanged;
  final ValueChanged<bool>? onDataSaverChanged;
  final ValueChanged<bool>? onDeviceNotificationsChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final AppSettingsPreferences preferences =
        model.draft ?? defaultAppSettingsPreferences;
    final Widget display = _SettingsCard(
      title: copy.appSettingsDisplaySectionTitle,
      icon: Icons.visibility_outlined,
      child: Column(
        children: <Widget>[
          ApSelectField(
            label: copy.appSettingsTextSizeLabel,
            helperText: copy.appSettingsTextSizeHelper,
            value: preferences.textSize.name,
            enabled: !readOnly,
            items: <String, String>{
              AppTextSizePreference.standard.name:
                  copy.appSettingsTextSizeStandard,
              AppTextSizePreference.large.name: copy.appSettingsTextSizeLarge,
            },
            onChanged: readOnly
                ? null
                : (String? value) {
                    if (value != null) {
                      onTextSizeChanged?.call(
                        AppTextSizePreference.values.byName(value),
                      );
                    }
                  },
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApSwitch(
            label: copy.appSettingsReduceMotionLabel,
            description: copy.appSettingsReduceMotionHelper,
            value: preferences.reduceMotion,
            onChanged: readOnly ? null : onReduceMotionChanged,
          ),
          const ApDivider(),
          ApSwitch(
            label: copy.appSettingsCaptionsLabel,
            description: copy.appSettingsCaptionsHelper,
            value: preferences.captions,
            onChanged: readOnly ? null : onCaptionsChanged,
          ),
        ],
      ),
    );
    final Widget data = _SettingsCard(
      title: copy.appSettingsLanguageDataSectionTitle,
      icon: Icons.language_rounded,
      child: Column(
        children: <Widget>[
          ApSelectField(
            label: copy.appSettingsLanguageLabel,
            helperText: copy.appSettingsLanguageHelper,
            value: preferences.language.name,
            enabled: !readOnly,
            items: <String, String>{
              AppLanguagePreference.vietnamese.name:
                  copy.appSettingsLanguageVietnamese,
              AppLanguagePreference.english.name:
                  copy.appSettingsLanguageEnglish,
            },
            onChanged: readOnly
                ? null
                : (String? value) {
                    if (value != null) {
                      onLanguageChanged?.call(
                        AppLanguagePreference.values.byName(value),
                      );
                    }
                  },
          ),
          const SizedBox(height: ApSpacing.cardSmall),
          ApSwitch(
            label: copy.appSettingsDataSaverLabel,
            description: copy.appSettingsDataSaverHelper,
            value: preferences.dataSaver,
            onChanged: readOnly ? null : onDataSaverChanged,
          ),
          const ApDivider(),
          ApSwitch(
            label: copy.appSettingsNotificationsLabel,
            description: copy.appSettingsNotificationsHelper,
            value: preferences.deviceNotifications,
            onChanged: readOnly ? null : onDeviceNotificationsChanged,
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool stack =
            constraints.maxWidth < ApBreakpoints.medium ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.7;
        if (stack) {
          return Column(
            children: <Widget>[
              display,
              const SizedBox(height: ApSpacing.groupSmall),
              data,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: display),
            const SizedBox(width: ApSpacing.groupSmall),
            Expanded(child: data),
          ],
        );
      },
    );
  }
}

final class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => ApCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, color: ApColorTokens.teal),
            const SizedBox(width: ApSpacing.ctaGap),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: ApColorTokens.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: ApSpacing.groupSmall),
        child,
      ],
    ),
  );
}

final class _SettingsStateCard extends StatelessWidget {
  const _SettingsStateCard({
    required this.model,
    required this.visualState,
    required this.copy,
  });

  final AppSettingsModel model;
  final AppSettingsVisualState visualState;
  final _AppSettingsCopy copy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final IconData icon = switch (visualState) {
      AppSettingsVisualState.loading => Icons.hourglass_top_rounded,
      AppSettingsVisualState.success => Icons.check_circle_outline_rounded,
      AppSettingsVisualState.offline => Icons.cloud_off_rounded,
      AppSettingsVisualState.permissionRequired ||
      AppSettingsVisualState.permissionDenied => Icons.notifications_outlined,
      AppSettingsVisualState.sessionExpired => Icons.lock_outline_rounded,
      AppSettingsVisualState.confirmation => Icons.fact_check_outlined,
      AppSettingsVisualState.recoverable => Icons.refresh_rounded,
      AppSettingsVisualState.blocking => Icons.shield_outlined,
      AppSettingsVisualState.defaultView ||
      AppSettingsVisualState.readOnly ||
      AppSettingsVisualState.reducedMotion ||
      AppSettingsVisualState.largeText => Icons.tune_rounded,
    };
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ApLayoutTokens.readableMaxWidth,
        ),
        child: ApCard(
          child: Semantics(
            container: true,
            liveRegion:
                visualState == AppSettingsVisualState.success ||
                visualState == AppSettingsVisualState.recoverable ||
                visualState == AppSettingsVisualState.permissionDenied,
            child: Column(
              children: <Widget>[
                Icon(
                  icon,
                  size: ApComponentTokens.stateIconSize,
                  color: visualState == AppSettingsVisualState.success
                      ? ApColorTokens.teal
                      : ApColorTokens.navy,
                ),
                const SizedBox(height: ApSpacing.groupSmall),
                Text(
                  copy.cardTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: ApColorTokens.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: ApSpacing.ctaGap),
                Text(
                  copy.cardMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: ApColorTokens.softInk),
                ),
                if (visualState ==
                    AppSettingsVisualState.confirmation) ...<Widget>[
                  const SizedBox(height: ApSpacing.groupSmall),
                  Text(
                    localizations.appSettingsChangedCount(
                      model.changedFieldCount,
                    ),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: ApColorTokens.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SettingsNotice extends StatelessWidget {
  const _SettingsNotice({required this.message, required this.success});

  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final Color color = success ? ApColorTokens.teal : ApColorTokens.blue;
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ApRadius.input),
            border: Border.all(color: color.withValues(alpha: 0.24)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(ApSpacing.cardSmall),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  success
                      ? Icons.check_circle_outline_rounded
                      : Icons.info_outline_rounded,
                  color: color,
                ),
                const SizedBox(width: ApSpacing.ctaGap),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ApColorTokens.softInk,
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
}

final class _SettingsActions extends StatelessWidget {
  const _SettingsActions({
    required this.model,
    required this.visualState,
    required this.onBack,
    required this.onHelp,
    required this.onSignIn,
    required this.onOpenDeviceSettings,
    required this.onCompleted,
    required this.onRetry,
    required this.onRestoreDefaults,
    required this.onReviewSave,
    required this.onCancelReview,
    required this.onRequestNotificationPermission,
    required this.onSave,
  });

  final AppSettingsModel model;
  final AppSettingsVisualState visualState;
  final VoidCallback? onBack;
  final VoidCallback? onHelp;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenDeviceSettings;
  final VoidCallback? onCompleted;
  final VoidCallback? onRetry;
  final VoidCallback? onRestoreDefaults;
  final VoidCallback? onReviewSave;
  final VoidCallback? onCancelReview;
  final VoidCallback? onRequestNotificationPermission;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations copy = AppLocalizations.of(context);
    final bool saveBusy = model.operation == AppSettingsOperation.save;
    final bool permissionBusy =
        model.operation == AppSettingsOperation.notificationPermission;
    final Widget? primary = switch (visualState) {
      AppSettingsVisualState.defaultView ||
      AppSettingsVisualState.reducedMotion ||
      AppSettingsVisualState.largeText => ApPrimaryButton(
        label: copy.appSettingsSaveAction,
        onPressed: model.isDirty ? onReviewSave : null,
      ),
      AppSettingsVisualState.loading => ApPrimaryButton(
        label: copy.appSettingsLoadingAction,
        onPressed: null,
        loading: true,
        loadingSemanticLabel: copy.appSettingsLoadingSemanticLabel,
      ),
      AppSettingsVisualState.success => ApPrimaryButton(
        label: copy.appSettingsDoneAction,
        onPressed: onCompleted,
      ),
      AppSettingsVisualState.recoverable || AppSettingsVisualState.offline =>
        ApPrimaryButton(label: copy.appSettingsRetryAction, onPressed: onRetry),
      AppSettingsVisualState.permissionRequired => ApPrimaryButton(
        label: copy.appSettingsAllowNotificationsAction,
        onPressed: onRequestNotificationPermission,
        loading: permissionBusy,
        loadingSemanticLabel: copy.appSettingsPermissionWorkingLabel,
      ),
      AppSettingsVisualState.permissionDenied => ApPrimaryButton(
        label: copy.appSettingsOpenDeviceSettingsAction,
        onPressed: onOpenDeviceSettings,
      ),
      AppSettingsVisualState.sessionExpired => ApPrimaryButton(
        label: copy.appSettingsSignInAction,
        onPressed: onSignIn,
      ),
      AppSettingsVisualState.confirmation => ApPrimaryButton(
        label: copy.appSettingsConfirmAction,
        onPressed: onSave,
        loading: saveBusy,
        loadingSemanticLabel: copy.appSettingsSavingSemanticLabel,
      ),
      AppSettingsVisualState.blocking ||
      AppSettingsVisualState.readOnly => null,
    };
    final String secondaryLabel = switch (visualState) {
      AppSettingsVisualState.defaultView ||
      AppSettingsVisualState.reducedMotion ||
      AppSettingsVisualState.largeText => copy.appSettingsRestoreAction,
      AppSettingsVisualState.confirmation => copy.appSettingsKeepEditingAction,
      AppSettingsVisualState.permissionDenied =>
        copy.appSettingsKeepNotificationsOffAction,
      AppSettingsVisualState.blocking ||
      AppSettingsVisualState.readOnly => copy.appSettingsHelpAction,
      AppSettingsVisualState.loading ||
      AppSettingsVisualState.success ||
      AppSettingsVisualState.recoverable ||
      AppSettingsVisualState.offline ||
      AppSettingsVisualState.permissionRequired ||
      AppSettingsVisualState.sessionExpired => copy.appSettingsBackAction,
    };
    final VoidCallback? secondaryAction = switch (visualState) {
      AppSettingsVisualState.defaultView ||
      AppSettingsVisualState.reducedMotion ||
      AppSettingsVisualState.largeText => onRestoreDefaults,
      AppSettingsVisualState.confirmation => onCancelReview,
      AppSettingsVisualState.permissionDenied => onCancelReview,
      AppSettingsVisualState.blocking ||
      AppSettingsVisualState.readOnly => onHelp,
      AppSettingsVisualState.loading ||
      AppSettingsVisualState.success ||
      AppSettingsVisualState.recoverable ||
      AppSettingsVisualState.offline ||
      AppSettingsVisualState.permissionRequired ||
      AppSettingsVisualState.sessionExpired => onBack,
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool row =
            primary != null &&
            constraints.maxWidth >= ApBreakpoints.compact &&
            MediaQuery.textScalerOf(context).scale(1) < 1.7;
        if (row) {
          return Row(
            children: <Widget>[
              Expanded(
                child: ApSecondaryButton(
                  label: secondaryLabel,
                  onPressed: secondaryAction,
                ),
              ),
              const SizedBox(width: ApSpacing.cardSmall),
              Expanded(child: primary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (primary != null) primary,
            if (primary != null) const SizedBox(height: ApSpacing.cardSmall),
            ApSecondaryButton(
              label: secondaryLabel,
              onPressed: secondaryAction,
            ),
          ],
        );
      },
    );
  }
}

AppSettingsVisualState resolveAppSettingsVisualState(
  BuildContext context,
  AppSettingsModel model,
) {
  if (model.step == AppSettingsStep.success) {
    return AppSettingsVisualState.success;
  }
  if (model.step == AppSettingsStep.confirmation) {
    return AppSettingsVisualState.confirmation;
  }
  final AppSettingsVisualState visualState = switch (model.screenState) {
    ApScreenLoading<AppSettingsSnapshot>() => AppSettingsVisualState.loading,
    ApScreenRecoverableError<AppSettingsSnapshot>() =>
      AppSettingsVisualState.recoverable,
    ApScreenBlockingError<AppSettingsSnapshot>() =>
      AppSettingsVisualState.blocking,
    ApScreenOfflineWithCache<AppSettingsSnapshot>() ||
    ApScreenOfflineWithoutCache<AppSettingsSnapshot>() =>
      AppSettingsVisualState.offline,
    ApScreenPermissionRequired<AppSettingsSnapshot>() =>
      AppSettingsVisualState.permissionRequired,
    ApScreenPermissionDenied<AppSettingsSnapshot>() =>
      AppSettingsVisualState.permissionDenied,
    ApScreenSessionExpired<AppSettingsSnapshot>() =>
      AppSettingsVisualState.sessionExpired,
    ApScreenReadOnly<AppSettingsSnapshot>() => AppSettingsVisualState.readOnly,
    ApScreenInitial<AppSettingsSnapshot>() ||
    ApScreenContent<AppSettingsSnapshot>() ||
    ApScreenEmpty<AppSettingsSnapshot>() => AppSettingsVisualState.defaultView,
  };
  if (visualState != AppSettingsVisualState.defaultView) {
    return visualState;
  }
  if (MediaQuery.textScalerOf(context).scale(1) >= 1.7) {
    return AppSettingsVisualState.largeText;
  }
  if (MediaQuery.disableAnimationsOf(context)) {
    return AppSettingsVisualState.reducedMotion;
  }
  return visualState;
}

final class _AppSettingsCopy {
  const _AppSettingsCopy({
    required this.overline,
    required this.title,
    required this.message,
    required this.cardTitle,
    required this.cardMessage,
  });

  final String overline;
  final String title;
  final String message;
  final String cardTitle;
  final String cardMessage;
}

_AppSettingsCopy _copyFor(
  AppLocalizations copy,
  AppSettingsVisualState state,
) => switch (state) {
  AppSettingsVisualState.loading => _AppSettingsCopy(
    overline: copy.appSettingsLoadingOverline,
    title: copy.appSettingsLoadingTitle,
    message: copy.appSettingsLoadingMessage,
    cardTitle: copy.appSettingsLoadingCardTitle,
    cardMessage: copy.appSettingsLoadingCardMessage,
  ),
  AppSettingsVisualState.success => _AppSettingsCopy(
    overline: copy.appSettingsSuccessOverline,
    title: copy.appSettingsSuccessTitle,
    message: copy.appSettingsSuccessMessage,
    cardTitle: copy.appSettingsSuccessCardTitle,
    cardMessage: copy.appSettingsSuccessCardMessage,
  ),
  AppSettingsVisualState.recoverable => _AppSettingsCopy(
    overline: copy.appSettingsRecoverableOverline,
    title: copy.appSettingsRecoverableTitle,
    message: copy.appSettingsRecoverableMessage,
    cardTitle: copy.appSettingsRecoverableCardTitle,
    cardMessage: copy.appSettingsRecoverableCardMessage,
  ),
  AppSettingsVisualState.blocking => _AppSettingsCopy(
    overline: copy.appSettingsBlockingOverline,
    title: copy.appSettingsBlockingTitle,
    message: copy.appSettingsBlockingMessage,
    cardTitle: copy.appSettingsProtectedCardTitle,
    cardMessage: copy.appSettingsProtectedCardMessage,
  ),
  AppSettingsVisualState.offline => _AppSettingsCopy(
    overline: copy.appSettingsOfflineOverline,
    title: copy.appSettingsOfflineTitle,
    message: copy.appSettingsOfflineMessage,
    cardTitle: copy.appSettingsOfflineCardTitle,
    cardMessage: copy.appSettingsOfflineCardMessage,
  ),
  AppSettingsVisualState.permissionRequired => _AppSettingsCopy(
    overline: copy.appSettingsPermissionOverline,
    title: copy.appSettingsPermissionTitle,
    message: copy.appSettingsPermissionMessage,
    cardTitle: copy.appSettingsPermissionCardTitle,
    cardMessage: copy.appSettingsPermissionCardMessage,
  ),
  AppSettingsVisualState.permissionDenied => _AppSettingsCopy(
    overline: copy.appSettingsDeniedOverline,
    title: copy.appSettingsDeniedTitle,
    message: copy.appSettingsDeniedMessage,
    cardTitle: copy.appSettingsDeniedCardTitle,
    cardMessage: copy.appSettingsDeniedCardMessage,
  ),
  AppSettingsVisualState.sessionExpired => _AppSettingsCopy(
    overline: copy.appSettingsExpiredOverline,
    title: copy.appSettingsExpiredTitle,
    message: copy.appSettingsExpiredMessage,
    cardTitle: copy.appSettingsProtectedCardTitle,
    cardMessage: copy.appSettingsProtectedCardMessage,
  ),
  AppSettingsVisualState.readOnly => _AppSettingsCopy(
    overline: copy.appSettingsReadOnlyOverline,
    title: copy.appSettingsReadOnlyTitle,
    message: copy.appSettingsReadOnlyMessage,
    cardTitle: copy.appSettingsReadOnlyTitle,
    cardMessage: copy.appSettingsReadOnlyMessage,
  ),
  AppSettingsVisualState.confirmation => _AppSettingsCopy(
    overline: copy.appSettingsConfirmationOverline,
    title: copy.appSettingsConfirmationTitle,
    message: copy.appSettingsConfirmationMessage,
    cardTitle: copy.appSettingsConfirmationCardTitle,
    cardMessage: copy.appSettingsConfirmationCardMessage,
  ),
  AppSettingsVisualState.reducedMotion => _AppSettingsCopy(
    overline: copy.appSettingsDefaultOverline,
    title: copy.appSettingsDefaultTitle,
    message: copy.appSettingsReducedMotionMessage,
    cardTitle: copy.appSettingsDefaultTitle,
    cardMessage: copy.appSettingsReducedMotionMessage,
  ),
  AppSettingsVisualState.largeText => _AppSettingsCopy(
    overline: copy.appSettingsDefaultOverline,
    title: copy.appSettingsDefaultTitle,
    message: copy.appSettingsLargeTextMessage,
    cardTitle: copy.appSettingsDefaultTitle,
    cardMessage: copy.appSettingsLargeTextMessage,
  ),
  AppSettingsVisualState.defaultView => _AppSettingsCopy(
    overline: copy.appSettingsDefaultOverline,
    title: copy.appSettingsDefaultTitle,
    message: copy.appSettingsDefaultMessage,
    cardTitle: copy.appSettingsDefaultTitle,
    cardMessage: copy.appSettingsDefaultMessage,
  ),
};

String _noticeFor(AppLocalizations copy, AppSettingsVisualState state) =>
    switch (state) {
      AppSettingsVisualState.success => copy.appSettingsSavedNotice,
      AppSettingsVisualState.permissionRequired ||
      AppSettingsVisualState.permissionDenied =>
        copy.appSettingsNotificationPermissionNotice,
      AppSettingsVisualState.readOnly => copy.appSettingsReadOnlyNotice,
      AppSettingsVisualState.confirmation => copy.appSettingsConfirmationNotice,
      AppSettingsVisualState.recoverable ||
      AppSettingsVisualState.offline => copy.appSettingsRetryNotice,
      AppSettingsVisualState.blocking ||
      AppSettingsVisualState.sessionExpired => copy.appSettingsProtectedNotice,
      AppSettingsVisualState.defaultView ||
      AppSettingsVisualState.loading ||
      AppSettingsVisualState.reducedMotion ||
      AppSettingsVisualState.largeText => copy.appSettingsNoChangeNotice,
    };

AppSettingsModel appSettingsPresentationModel(
  AppSettingsVisualState visualState,
) {
  final AppSettingsSnapshot snapshot =
      visualState == AppSettingsVisualState.readOnly
      ? syntheticAppSettingsSnapshot.copyWith(
          access: AppSettingsAccess.readOnly,
        )
      : visualState == AppSettingsVisualState.permissionRequired ||
            visualState == AppSettingsVisualState.permissionDenied
      ? syntheticAppSettingsSnapshot.copyWith(
          notificationPermission:
              visualState == AppSettingsVisualState.permissionDenied
              ? DeviceNotificationPermission.denied
              : DeviceNotificationPermission.notDetermined,
        )
      : syntheticAppSettingsSnapshot;
  final ApScreenState<AppSettingsSnapshot> screenState = switch (visualState) {
    AppSettingsVisualState.loading =>
      const ApScreenLoading<AppSettingsSnapshot>(),
    AppSettingsVisualState.recoverable =>
      const ApScreenRecoverableError<AppSettingsSnapshot>(
        ApFailure(code: ApErrorCode.timeout, message: 'synthetic-recoverable'),
      ),
    AppSettingsVisualState.blocking =>
      const ApScreenBlockingError<AppSettingsSnapshot>(
        ApFailure(code: ApErrorCode.unavailable, message: 'synthetic-blocking'),
      ),
    AppSettingsVisualState.offline =>
      ApScreenOfflineWithCache<AppSettingsSnapshot>(snapshot),
    AppSettingsVisualState.permissionRequired =>
      const ApScreenPermissionRequired<AppSettingsSnapshot>(),
    AppSettingsVisualState.permissionDenied =>
      const ApScreenPermissionDenied<AppSettingsSnapshot>(),
    AppSettingsVisualState.sessionExpired =>
      const ApScreenSessionExpired<AppSettingsSnapshot>(),
    AppSettingsVisualState.readOnly => ApScreenReadOnly<AppSettingsSnapshot>(
      snapshot,
    ),
    AppSettingsVisualState.defaultView ||
    AppSettingsVisualState.success ||
    AppSettingsVisualState.confirmation ||
    AppSettingsVisualState.reducedMotion ||
    AppSettingsVisualState.largeText => ApScreenContent<AppSettingsSnapshot>(
      snapshot,
    ),
  };
  return AppSettingsModel(
    screenState: screenState,
    lastKnown: snapshot,
    draft: visualState == AppSettingsVisualState.confirmation
        ? snapshot.preferences.copyWith(reduceMotion: true, dataSaver: false)
        : snapshot.preferences,
    step: visualState == AppSettingsVisualState.success
        ? AppSettingsStep.success
        : visualState == AppSettingsVisualState.confirmation
        ? AppSettingsStep.confirmation
        : AppSettingsStep.editing,
    operation: AppSettingsOperation.none,
    receipt: visualState == AppSettingsVisualState.success
        ? AppSettingsSaveReceipt(snapshot: snapshot.copyWith(version: 4))
        : null,
  );
}
