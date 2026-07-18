import 'package:ap_foundation/ap_foundation.dart';

abstract interface class ContentPackResolver {
  Future<ApResult<Uri>> resolveImmutablePack(String packVersionId);
}

abstract interface class EntitlementResolver {
  Future<ApResult<bool>> canUseOwnedDigitalCore(String localOwnershipReference);
}

abstract interface class LinkerClient {
  Future<ApResult<String>> resolveSyntheticCombination(
    List<String> publicIdentifiers,
  );
}

abstract interface class SessionPlanResolver {
  Future<ApResult<Map<String, Object?>>> resolveApprovedPlan(String planId);
}

abstract interface class OfflineFallbackResolver {
  Future<ApResult<Uri>> resolveFallback(String immutableAssetId);
}
