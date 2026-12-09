class HandoffModel {
  final String? handoffCode;
  final int? expiresInSeconds;
  final String? handoffUrl;
  final String? webBase;

  HandoffModel({
    required this.handoffCode,
    required this.expiresInSeconds,
    required this.handoffUrl,
    required this.webBase,
  });

  factory HandoffModel.fromJson(Map<String, dynamic> json) => HandoffModel(
    handoffCode: json["handoff_code"],
    expiresInSeconds: json["expires_in_seconds"],
    handoffUrl: json["handoff_url"],
    webBase: json["web_base"],
  );

  Map<String, dynamic> toJson() => {
    "handoff_code": handoffCode,
    "expires_in_seconds": expiresInSeconds,
    "handoff_url": handoffUrl,
    "web_base": webBase,
  };
}
