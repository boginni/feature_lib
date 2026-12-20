import 'mcp_tool_result_entity.dart';

/// One thing an agent can ask the MCP server to do.
class McpToolEntity {
  const McpToolEntity({
    required this.name,
    required this.description,
    required this.inputSchema,
    required this.answer,
  });

  final String name;

  /// What the agent reads to choose it.
  final String description;

  /// JSON Schema of its arguments.
  final Map<String, Object?> inputSchema;

  final Future<McpToolResultEntity> Function(Map<String, Object?> arguments)
  answer;

  Map<String, Object?> toJson() {
    return {
      'name': name,
      'description': description,
      'inputSchema': inputSchema,
    };
  }
}
