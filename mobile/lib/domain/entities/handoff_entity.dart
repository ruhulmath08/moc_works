class HandoffEntity {
  const HandoffEntity({
    required this.handoffCode,
    required this.expiresInSeconds,
    required this.handoffUrl,
    required this.webBase,
  });

  final String? handoffCode;
  final int? expiresInSeconds;
  final String? handoffUrl;
  final String? webBase;
}
