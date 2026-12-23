/// Where the MCP server's program is and whether agents can start it.
class McpConnectionEntity {
  const McpConnectionEntity({
    required this.serverName,
    required this.programPath,
    required this.isProgramBuilt,
    required this.registeredCommand,
    required this.registerCommand,
    required this.unregisterCommand,
    required this.buildCommand,
    required this.activityFilePath,
    required this.dataFolder,
  });

  final String serverName;

  /// The program agents start: the registered one, or where the app builds it.
  final String programPath;

  final bool isProgramBuilt;

  /// What Claude Code starts for [serverName], from its user settings; empty when it isn't registered.
  final String registeredCommand;

  final String registerCommand;

  final String unregisterCommand;

  final String buildCommand;

  final String activityFilePath;

  final String dataFolder;

  bool get isRegisteredInClaudeCode => registeredCommand.isNotEmpty;
}
