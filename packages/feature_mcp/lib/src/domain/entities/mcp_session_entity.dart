import 'mcp_tool_call_entity.dart';

/// One run of the MCP server: an agent's client started it and talked to it.
class McpSessionEntity {
  const McpSessionEntity({
    required this.pid,
    required this.startedAt,
    required this.clientName,
    required this.isRunning,
    required this.toolCalls,
  });

  final int pid;

  final DateTime startedAt;

  /// `claude-code 2.1.0`; empty when the client didn't say.
  final String clientName;

  final bool isRunning;

  /// Oldest first.
  final List<McpToolCallEntity> toolCalls;
}
