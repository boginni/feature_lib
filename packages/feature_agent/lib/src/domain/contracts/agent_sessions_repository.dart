import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/agent_conversation_entity.dart';
import '../entities/live_agent_session_entity.dart';

abstract interface class AgentSessionsRepository {
  /// Every running session, inside the app or not.
  Future<Result<List<LiveAgentSessionEntity>>> liveSessions();

  /// A folder's conversations, newest first, until [limit] of them count.
  Future<Result<List<AgentConversationEntity>>> conversations(
    String folder, {
    required int limit,
    required bool Function(AgentConversationEntity conversation) countsToLimit,
  });
}
