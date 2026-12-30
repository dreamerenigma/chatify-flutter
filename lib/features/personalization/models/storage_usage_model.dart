class StorageUsageModel {
  final int usedBytes;
  final int totalBytes;

  const StorageUsageModel({
    required this.usedBytes,
    required this.totalBytes,
  });

  int get freeBytes => (totalBytes - usedBytes).clamp(0, totalBytes);
  double get usedProgress => totalBytes == 0 ? 0 : (usedBytes / totalBytes).clamp(0.0, 1.0);
  bool get hasUsedStorage => usedBytes > 0;
}