import 'mcp_tool_info_entity.dart';

/// Everything an agent reads from the MCP server: asked from the program itself.
class McpDescriptionEntity {
  const McpDescriptionEntity({
    required this.serverName,
    required this.serverVersion,
    required this.protocolVersion,
    required this.instructions,
    required this.guide,
    required this.tools,
  });

  final String serverName;

  final String serverVersion;

  final String protocolVersion;

  /// Shown to the agent when it connects, before it calls anything.
  final String instructions;

  /// What `get_guide` answers.
  final String guide;

  /// Hidden ones included.
  final List<McpToolInfoEntity> tools;
}
