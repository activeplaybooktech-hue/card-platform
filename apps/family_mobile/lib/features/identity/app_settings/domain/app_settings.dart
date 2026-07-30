import 'package:ap_foundation/ap_foundation.dart';

enum AppSettingsAccess { manage, readOnly }

enum AppTextSizePreference { standard, large }

enum AppLanguagePreference { vietnamese, english }

enum DeviceNotificationPermission { granted, denied, notDetermined }

final class AppSettingsPreferences {
  const AppSettingsPreferences({
    required this.textSize,
    required this.reduceMotion,
    required this.captions,
    required this.language,
    required this.dataSaver,
    required this.deviceNotifications,
  });

  final AppTextSizePreference textSize;
  final bool reduceMotion;
  final bool captions;
  final AppLanguagePreference language;
  final bool dataSaver;
  final bool deviceNotifications;

  AppSettingsPreferences copyWith({
    AppTextSizePreference? textSize,
    bool? reduceMotion,
    bool? captions,
    AppLanguagePreference? language,
    bool? dataSaver,
    bool? deviceNotifications,
  }) => AppSettingsPreferences(
    textSize: textSize ?? this.textSize,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    captions: captions ?? this.captions,
    language: language ?? this.language,
    dataSaver: dataSaver ?? this.dataSaver,
    deviceNotifications: deviceNotifications ?? this.deviceNotifications,
  );

  bool hasSameValues(AppSettingsPreferences other) =>
      textSize == other.textSize &&
      reduceMotion == other.reduceMotion &&
      captions == other.captions &&
      language == other.language &&
      dataSaver == other.dataSaver &&
      deviceNotifications == other.deviceNotifications;

  int changedFieldCount(AppSettingsPreferences other) {
    var count = 0;
    if (textSize != other.textSize) count += 1;
    if (reduceMotion != other.reduceMotion) count += 1;
    if (captions != other.captions) count += 1;
    if (language != other.language) count += 1;
    if (dataSaver != other.dataSaver) count += 1;
    if (deviceNotifications != other.deviceNotifications) count += 1;
    return count;
  }
}

final class AppSettingsSnapshot {
  const AppSettingsSnapshot({
    required this.version,
    required this.access,
    required this.preferences,
    required this.notificationPermission,
  });

  final int version;
  final AppSettingsAccess access;
  final AppSettingsPreferences preferences;
  final DeviceNotificationPermission notificationPermission;

  bool get canEdit => access == AppSettingsAccess.manage;

  AppSettingsSnapshot copyWith({
    int? version,
    AppSettingsAccess? access,
    AppSettingsPreferences? preferences,
    DeviceNotificationPermission? notificationPermission,
  }) => AppSettingsSnapshot(
    version: version ?? this.version,
    access: access ?? this.access,
    preferences: preferences ?? this.preferences,
    notificationPermission:
        notificationPermission ?? this.notificationPermission,
  );
}

final class AppSettingsLoadRequest {
  const AppSettingsLoadRequest({required this.correlationId});

  final ApCorrelationId correlationId;
}

final class SaveAppSettingsRequest {
  const SaveAppSettingsRequest({
    required this.expectedVersion,
    required this.preferences,
    required this.correlationId,
    required this.idempotencyKey,
  });

  final int expectedVersion;
  final AppSettingsPreferences preferences;
  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

final class AppSettingsSaveReceipt {
  const AppSettingsSaveReceipt({required this.snapshot});

  final AppSettingsSnapshot snapshot;
}

enum AppSettingsFailureReason {
  malformedProjection,
  contractUnavailable,
  accessDenied,
  sessionExpired,
  staleVersion,
  idempotencyConflict,
  auditFailed,
  offline,
  timeout,
  unavailable,
  unknown,
}

sealed class AppSettingsLoadResult {
  const AppSettingsLoadResult();
}

final class AppSettingsLoadSucceeded extends AppSettingsLoadResult {
  const AppSettingsLoadSucceeded(this.snapshot);

  final AppSettingsSnapshot snapshot;
}

final class AppSettingsLoadFailed extends AppSettingsLoadResult {
  const AppSettingsLoadFailed({required this.reason, required this.failure});

  final AppSettingsFailureReason reason;
  final ApFailure failure;
}

sealed class SaveAppSettingsResult {
  const SaveAppSettingsResult();
}

final class SaveAppSettingsSucceeded extends SaveAppSettingsResult {
  const SaveAppSettingsSucceeded(this.receipt);

  final AppSettingsSaveReceipt receipt;
}

final class SaveAppSettingsFailed extends SaveAppSettingsResult {
  const SaveAppSettingsFailed({required this.reason, required this.failure});

  final AppSettingsFailureReason reason;
  final ApFailure failure;
}

sealed class DeviceNotificationPermissionResult {
  const DeviceNotificationPermissionResult();
}

final class DeviceNotificationPermissionResolved
    extends DeviceNotificationPermissionResult {
  const DeviceNotificationPermissionResolved(this.permission);

  final DeviceNotificationPermission permission;
}

final class DeviceNotificationPermissionFailed
    extends DeviceNotificationPermissionResult {
  const DeviceNotificationPermissionFailed(this.failure);

  final ApFailure failure;
}

abstract interface class AppSettingsGateway {
  Future<AppSettingsLoadResult> load(AppSettingsLoadRequest request);

  Future<SaveAppSettingsResult> save(SaveAppSettingsRequest request);
}

abstract interface class DeviceNotificationPermissionGateway {
  Future<DeviceNotificationPermissionResult> request();
}

const AppSettingsPreferences defaultAppSettingsPreferences =
    AppSettingsPreferences(
      textSize: AppTextSizePreference.standard,
      reduceMotion: false,
      captions: true,
      language: AppLanguagePreference.vietnamese,
      dataSaver: true,
      deviceNotifications: true,
    );

const AppSettingsSnapshot syntheticAppSettingsSnapshot = AppSettingsSnapshot(
  version: 3,
  access: AppSettingsAccess.manage,
  preferences: defaultAppSettingsPreferences,
  notificationPermission: DeviceNotificationPermission.granted,
);
