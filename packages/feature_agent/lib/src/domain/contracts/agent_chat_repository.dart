import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/chat_event_entity.dart';
import '../entities/start_agent_chat_params_entity.dart';
import 'agent_chat_channel.dart';

abstract interface class AgentChatRepository {
  Future<Result<AgentChatChannel>> start(StartAgentChatParamsEntity params);

  /// What the agent itself saved of a session, for chats the app has no
  /// history of (started in a terminal, or before history was saved).
  Future<Result<List<ChatEventEntity>>> history(String sessionId);
}
