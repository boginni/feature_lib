class AgentConversationEntity {
  final String sessionId;
  final String workingDirectory;
  final String name;
  final String title;
  final String firstPrompt;
  final DateTime? lastActivityAt;
  final int? contextTokens;

  const AgentConversationEntity({
    required this.sessionId,
    required this.workingDirectory,
    this.name = '',
    this.title = '',
    this.firstPrompt = '',
    this.lastActivityAt,
    this.contextTokens,
  });
}
