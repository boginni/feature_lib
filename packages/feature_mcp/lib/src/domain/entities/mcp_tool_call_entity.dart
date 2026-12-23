/// One tool an agent called, with what it sent and what it got back.
class McpToolCallEntity {
  const McpToolCallEntity({
    required this.calledAt,
    required this.toolName,
    required this.argumentsText,
    required this.answerText,
    required this.isError,
  });

  final DateTime calledAt;

  final String toolName;

  /// Indented JSON.
  final String argumentsText;

  final String answerText;

  /// The tool refused or failed, and told the agent why.
  final bool isError;
}
