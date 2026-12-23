class AgentChatRecordEntity {
  final String sessionId;
  final String providerId;
  final String model;
  final String name;
  final String workingDirectory;
  final DateTime startedAt;
  final DateTime updatedAt;

  const AgentChatRecordEntity({
    required this.sessionId,
    required this.providerId,
    required this.model,
    required this.workingDirectory,
    required this.startedAt,
    required this.updatedAt,
    this.name = '',
  });

  AgentChatRecordEntity copyWith({
    String? model,
    String? name,
    DateTime? updatedAt,
  }) => AgentChatRecordEntity(
    sessionId: sessionId,
    providerId: providerId,
    model: model ?? this.model,
    name: name ?? this.name,
    workingDirectory: workingDirectory,
    startedAt: startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
