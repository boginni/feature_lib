import '../contracts/agent_chat_repository.dart';
import '../contracts/agent_command_repository.dart';
import '../contracts/agent_runs_repository.dart';
import '../contracts/agent_sessions_repository.dart';
import '../contracts/agent_usage_repository.dart';
import '../entities/agent_provider_entity.dart';

/// One coding agent: what it is and what it can do. The capabilities it lacks
/// are null, and the screens built on them hide.
class AgentAdapter {
  const AgentAdapter({
    required this.provider,
    required this.chat,
    required this.command,
    required this.runs,
    this.sessions,
    this.usage,
  });

  final AgentProviderEntity provider;
  final AgentChatRepository chat;
  final AgentCommandRepository command;
  final AgentRunsRepository runs;
  final AgentSessionsRepository? sessions;
  final AgentUsageRepository? usage;
}
