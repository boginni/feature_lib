class ClaudeAgentSettingsEntity {
  const ClaudeAgentSettingsEntity({
    this.claudeDirectory = '',
    this.defaultModel = 'claude-opus-5-5',
    this.models = const [
      'claude-opus-5-5',
      'claude-sonnet-5-5',
      'claude-haiku-5-5',
    ],
    this.defaultWorkingDirectory = '',
    this.promptVariable = 'AGENT_PROMPT',
    this.runNamePrefix = '[agent] ',
  });

  /// Empty means `~/.claude`.
  final String claudeDirectory;
  final String defaultModel;
  final List<String> models;

  /// Where a chat starts when it is given no folder; empty means the current one.
  final String defaultWorkingDirectory;

  /// The environment variable carrying an unattended agent's prompt to its
  /// terminal.
  final String promptVariable;

  /// Put before the session name of the agents the app starts unattended.
  final String runNamePrefix;
}
