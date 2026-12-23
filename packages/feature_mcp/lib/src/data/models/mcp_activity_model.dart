import 'dart:convert';

import '../../domain/entities/mcp_session_entity.dart';
import '../../domain/entities/mcp_tool_call_entity.dart';
import 'mcp_session_model.dart';

/// The MCP server's diary lines (`McpActivityDatasource`), grouped into sessions by pid.
class McpActivityModel {
  const McpActivityModel(this.events);

  /// Oldest first.
  final List<Map<String, Object?>> events;

  /// Newest first. A tool call whose session start was cut from the diary starts its own session.
  /// [runningPids] are the pids still running the program.
  List<McpSessionEntity> sessions({required Set<int> runningPids}) {
    final sessionsInOrder = <McpSessionModel>[];
    final openSessionsByPid = <int, McpSessionModel>{};

    for (final event in events) {
      final pid = event['pid'] as int? ?? 0;
      final time = DateTime.tryParse(event['at'] as String? ?? '')?.toLocal();
      final kind = event['event'] as String? ?? '';
      final isSessionStart = kind == 'started';

      if (time == null) {
        continue;
      }

      if (isSessionStart || openSessionsByPid[pid] == null) {
        final session = McpSessionModel(
          pid: pid,
          startedAt: time,
          clientName: isSessionStart ? event['client'] as String? ?? '' : '',
        );

        sessionsInOrder.add(session);
        openSessionsByPid[pid] = session;
      }

      if (kind == 'tool') {
        openSessionsByPid[pid]!.toolCalls.add(
          McpToolCallEntity(
            calledAt: time,
            toolName: event['tool'] as String? ?? '',
            argumentsText: const JsonEncoder.withIndent(
              '  ',
            ).convert(event['arguments'] ?? const <String, Object?>{}),
            answerText: event['answer'] as String? ?? '',
            isError: event['isError'] == true,
          ),
        );
      }
    }

    final newestPerPid = {
      for (final session in sessionsInOrder) session.pid: session,
    };

    return [
      for (final session in sessionsInOrder.reversed)
        McpSessionEntity(
          pid: session.pid,
          startedAt: session.startedAt,
          clientName: session.clientName,
          isRunning:
              identical(newestPerPid[session.pid], session) &&
              runningPids.contains(session.pid),
          toolCalls: List.unmodifiable(session.toolCalls),
        ),
    ];
  }

  /// Each pid that appears, so the caller can ask which still run.
  Set<int> get pids => {for (final event in events) event['pid'] as int? ?? 0};
}
