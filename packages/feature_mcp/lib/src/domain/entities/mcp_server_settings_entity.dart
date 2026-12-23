/// Everything that makes one app's MCP server its own: name, program, folders and default texts.
///
/// The app builds one, the same in its MCP program and in its Flutter app, so both agree on paths.
class McpServerSettingsEntity {
  const McpServerSettingsEntity({
    required this.serverName,
    required this.programName,
    required this.projectFolder,
    required this.dataFolder,
    required this.defaultInstructions,
    required this.defaultGuide,
    this.guideToolDescription =
        'How to use this server and what to know first. Call it before anything else.',
    this.serverVersion = '0.1.0',
    this.programArguments = const [],
    this.protocolVersion = '2025-06-18',
  });

  /// How Claude Code names it: `ec2-manager`.
  final String serverName;

  /// The entry point `bin/<programName>.dart` and the built program's name: `ec2_manager_mcp`.
  final String programName;

  /// The app's repository, where the program is built; empty when the app can't tell.
  final String projectFolder;

  /// Where the edited texts, the hidden tools and the activity log are kept.
  final String dataFolder;

  /// What agents read when they connect, until it is edited in the app.
  final String defaultInstructions;

  /// What `get_guide` answers, until it is edited in the app.
  final String defaultGuide;

  /// What agents read to decide when to call `get_guide`.
  final String guideToolDescription;

  final String serverVersion;

  /// Given to the program when Claude Code starts it.
  final List<String> programArguments;

  /// Answered when the client doesn't say which it speaks, and asked with by the app.
  final String protocolVersion;

  String get entryPoint => 'bin/$programName.dart';

  String get programPath {
    return projectFolder.isEmpty
        ? ''
        : '$projectFolder/build/mcp/bundle/bin/$programName';
  }

  String get buildCommand {
    return [
      if (projectFolder.isNotEmpty) "cd '$projectFolder' &&",
      'dart build cli -t $entryPoint -o build/mcp',
    ].join(' ');
  }

  String get registerCommand {
    return [
      'claude mcp add --scope user $serverName --',
      "'$programPath'",
      for (final argument in programArguments) "'$argument'",
    ].join(' ');
  }

  String get unregisterCommand => 'claude mcp remove --scope user $serverName';

  String get instructionsFilePath => '$dataFolder/instructions.md';

  String get guideFilePath => '$dataFolder/guide.md';

  String get hiddenToolsFilePath => '$dataFolder/hidden_tools.json';

  String get activityFilePath => '$dataFolder/activity.jsonl';

  /// Set to `1` when the app starts the program only to read it: it records nothing and lists hidden tools too.
  String get previewVariableName {
    return '${serverName.toUpperCase().replaceAll('-', '_')}_MCP_PREVIEW';
  }
}
