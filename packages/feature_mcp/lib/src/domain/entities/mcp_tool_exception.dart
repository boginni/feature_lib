/// A tool's arguments can't be used: the agent gets [message] and tries again.
class McpToolException implements Exception {
  const McpToolException(this.message);

  final String message;

  @override
  String toString() => message;
}
