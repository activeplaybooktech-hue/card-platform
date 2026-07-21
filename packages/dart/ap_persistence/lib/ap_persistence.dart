abstract interface class ApLocalDatabase {
  Future<void> close();
  Future<void> runHealthCheck();
}

abstract interface class ApOfflinePackStore {
  Future<List<int>?> read(String immutablePackId);
  Future<void> write(
    String immutablePackId,
    List<int> bytes, {
    required String checksum,
  });
}

abstract interface class ApAssetManifestStore {
  Future<Map<String, Object?>?> read(String manifestId);
  Future<void> write(String manifestId, Map<String, Object?> manifest);
}

abstract interface class ApPendingEventStore {
  Future<void> append(Map<String, Object?> event);
  Future<List<Map<String, Object?>>> pending();
}
