import 'package:feature_agent/feature_agent.dart';

import 'data/claude_agent_chat_repository_impl.dart';
import 'data/claude_chat_datasource.dart';
import 'data/claude_cli_datasource.dart';
import 'data/claude_command_repository_impl.dart';
import 'data/claude_datasource.dart';
import 'data/claude_runs_repository_impl.dart';
import 'data/claude_session_datasource.dart';
import 'data/claude_sessions_repository_impl.dart';
import 'data/claude_transcripts_store.dart';
import 'data/claude_usage_repository_impl.dart';
import 'domain/claude_agent_settings_entity.dart';

/// Claude Code as an [AgentAdapter]. Build it once: the sessions and usage
/// remember how far they've read `~/.claude`.
class ClaudeAgentAdapterFactory {
  const ClaudeAgentAdapterFactory(this.settings);

  static const providerId = 'claude';

  final ClaudeAgentSettingsEntity settings;

  AgentAdapter build() {
    final claudeDatasource = ClaudeDatasource(
      settings.claudeDirectory,
      store: ClaudeTranscriptsStore(),
    );

    return AgentAdapter(
      provider: AgentProviderEntity(
        id: providerId,
        name: 'Claude Code',
        defaultModel: settings.defaultModel,
        models: settings.models,
        permissionModes: ChatPermissionModeEnum.values,
        instructionFiles: const ['CLAUDE.md'],
        configFolders: const ['.claude'],
        canChooseSessionId: true,
        canInterrupt: true,
        canAskPermission: true,
      ),
      chat: ClaudeAgentChatRepositoryImpl(ClaudeChatDatasource(settings)),
      command: ClaudeCommandRepositoryImpl(ClaudeCliDatasource(settings)),
      runs: ClaudeRunsRepositoryImpl(
        ClaudeSessionDatasource(settings.claudeDirectory),
      ),
      sessions: ClaudeSessionsRepositoryImpl(claudeDatasource),
      usage: ClaudeUsageRepositoryImpl(claudeDatasource),
    );
  }
}
