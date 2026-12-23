import 'chat_event_entity.dart';

class AgentChatHistoryPageEntity {
  final List<ChatEventEntity> events;
  final int start;

  const AgentChatHistoryPageEntity({required this.events, required this.start});

  static const empty = AgentChatHistoryPageEntity(events: [], start: 0);

  bool get hasEarlier => start > 0;
}
