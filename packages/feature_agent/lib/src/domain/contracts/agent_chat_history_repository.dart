import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/agent_chat_history_page_entity.dart';
import '../entities/agent_chat_record_entity.dart';
import '../entities/chat_event_entity.dart';

abstract interface class AgentChatHistoryRepository {
  Future<Result<List<AgentChatRecordEntity>>> records();

  Future<Result<AgentChatRecordEntity?>> recordOf(String sessionId);

  Future<Result<void>> saveRecord(AgentChatRecordEntity record);

  Future<Result<void>> appendEvents(
    String sessionId,
    List<ChatEventEntity> events,
  );

  /// Up to [limit] events ending before [end], the latest when [end] is null.
  Future<Result<AgentChatHistoryPageEntity>> events(
    String sessionId, {
    int? end,
    int limit = 200,
  });
}
