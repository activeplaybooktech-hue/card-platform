import 'dart:math';

import 'package:ap_foundation/ap_foundation.dart';

final class HouseholdCommandMetadata {
  const HouseholdCommandMetadata({
    required this.correlationId,
    required this.idempotencyKey,
  });

  final ApCorrelationId correlationId;
  final ApIdempotencyKey idempotencyKey;
}

abstract interface class HouseholdCommandMetadataFactory {
  HouseholdCommandMetadata next();
}

abstract interface class HouseholdCorrelationIdFactory {
  ApCorrelationId nextCorrelationId();
}

/// Creates opaque command identifiers without importing a provider SDK.
final class SecureHouseholdCommandMetadataFactory
    implements HouseholdCommandMetadataFactory, HouseholdCorrelationIdFactory {
  SecureHouseholdCommandMetadataFactory({Random? random})
    : _random = random ?? Random.secure();

  final Random _random;

  @override
  HouseholdCommandMetadata next() => HouseholdCommandMetadata(
    correlationId: nextCorrelationId(),
    idempotencyKey: ApIdempotencyKey('mobile-${_uuidV4()}'),
  );

  @override
  ApCorrelationId nextCorrelationId() => ApCorrelationId(_uuidV4());

  String _uuidV4() {
    final List<int> bytes = List<int>.generate(
      16,
      (int index) => _random.nextInt(256),
      growable: false,
    );
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    final String hex = bytes
        .map((int value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
