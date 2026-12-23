import 'dart:convert';
import 'dart:math';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/agent_chat_history_repository.dart';
import '../domain/entities/agent_chat_history_page_entity.dart';
import '../domain/entities/agent_chat_record_entity.dart';
import '../domain/entities/chat_event_entity.dart';
import 'agent_chat_history_datasource.dart';
import 'models/agent_chat_record_model.dart';
import 'models/chat_event_model.dart';

class AgentChatHistoryRepositoryImpl implements AgentChatHistoryRepository {
  const AgentChatHistoryRepositoryImpl(this.datasource);

  final AgentChatHistoryDatasource datasource;

  @override
  Future<Result<List<AgentChatRecordEntity>>> records() async {
    try {
      return Result.success(
        [
          for (final json in await datasource.records())
            ?const AgentChatRecordModel().fromJson(json),
        ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AgentChatRecordEntity?>> recordOf(String sessionId) async {
    try {
      final json = await datasource.recordOf(sessionId);

      return Result.success(
        json == null ? null : const AgentChatRecordModel().fromJson(json),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> saveRecord(AgentChatRecordEntity record) async {
    try {
      await datasource.saveRecord(
        record.sessionId,
        const AgentChatRecordModel().toJson(record),
      );

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> appendEvents(
    String sessionId,
    List<ChatEventEntity> events,
  ) async {
    try {
      await datasource.appendEvents(sessionId, [
        for (final event in events) ?const ChatEventModel().toJson(event),
      ]);

      return const Result.success(null);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AgentChatHistoryPageEntity>> events(
    String sessionId, {
    int? end,
    int limit = 200,
  }) async {
    try {
      final lines = await datasource.eventLines(sessionId);
      final pageEnd = min(end ?? lines.length, lines.length);
      final start = max(0, pageEnd - limit);

      return Result.success(
        AgentChatHistoryPageEntity(
          start: start,
          events: [
            for (final line in lines.sublist(start, pageEnd)) ?_eventOf(line),
          ],
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  ChatEventEntity? _eventOf(String line) {
    try {
      final json = jsonDecode(line);

      return json is Map<String, dynamic>
          ? const ChatEventModel().fromJson(json)
          : null;
    } on FormatException {
      return null;
    }
  }
}
