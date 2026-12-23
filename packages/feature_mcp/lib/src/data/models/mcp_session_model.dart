import '../../domain/entities/mcp_tool_call_entity.dart';

/// A session while its diary lines are read.
class McpSessionModel {
  McpSessionModel({
    required this.pid,
    required this.startedAt,
    required this.clientName,
  });

  final int pid;

  final DateTime startedAt;

  final String clientName;

  final toolCalls = <McpToolCallEntity>[];
}
