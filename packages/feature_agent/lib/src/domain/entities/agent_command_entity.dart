class AgentCommandEntity {
  final String command;
  final Map<String, String> environment;

  const AgentCommandEntity({
    required this.command,
    this.environment = const {},
  });
}
