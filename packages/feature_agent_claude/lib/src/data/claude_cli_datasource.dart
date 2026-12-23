import 'package:feature_agent/feature_agent.dart';

import '../domain/claude_agent_settings_entity.dart';

class ClaudeCliDatasource {
  const ClaudeCliDatasource(this.settings);

  final ClaudeAgentSettingsEntity settings;

  String terminalCommand(StartAgentTerminalParamsEntity params) {
    final prompt = params.prompt;

    return [
      if (params.addDirectories.isNotEmpty)
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1',
      'claude --model ${params.model ?? settings.defaultModel}',
      if (params.resumeSessionId case final sessionId?)
        '-r ${_quoteForShell(sessionId)}'
      else if (prompt == null)
        '-r',
      '--name ${_quoteForShell(prompt == null ? params.name : '${settings.runNamePrefix}${params.name}')}',
      if (prompt != null ||
          params.permissionMode == ChatPermissionModeEnum.auto)
        '--permission-mode auto',
      if (params.sessionId case final sessionId?
          when params.resumeSessionId == null)
        '--session-id ${_quoteForShell(sessionId)}',

      for (final directory in params.addDirectories)
        '--add-dir ${_quoteForShell(directory)}',

      if (prompt != null) '-- "\$${settings.promptVariable}"',
    ].join(' ');
  }

  /// The command is typed into the shell through the PTY, whose line buffer
  /// holds 4 KB and whose write blocks the UI thread while it is full, so a
  /// long prompt travels in the shell's environment instead.
  Map<String, String> terminalEnvironment(
    StartAgentTerminalParamsEntity params,
  ) => {
    if (params.prompt case final prompt?)
      settings.promptVariable: prompt.trim(),
  };

  String _quoteForShell(String argument) =>
      "'${argument.replaceAll("'", r"'\''")}'";
}
