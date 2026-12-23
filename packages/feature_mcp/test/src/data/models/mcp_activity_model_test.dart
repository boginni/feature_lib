import 'package:feature_mcp/src/data/models/mcp_activity_model.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given two sessions of the MCP server, one still running '
    'when the diary is read '
    'then they come newest first, each with its own tool calls',
    () {
      final sessions = const McpActivityModel([
        {
          'event': 'started',
          'client': 'claude-code 2.1.0',
          'pid': 10,
          'at': '2026-12-18T10:00:00Z',
        },
        {
          'event': 'tool',
          'tool': 'list_servers',
          'arguments': <String, Object?>{},
          'answer': '{}',
          'isError': false,
          'pid': 10,
          'at': '2026-12-18T10:00:01Z',
        },
        {
          'event': 'started',
          'client': '',
          'pid': 20,
          'at': '2026-12-18T11:00:00Z',
        },
        {
          'event': 'tool',
          'tool': 'save_service',
          'arguments': {'name': 'Shop'},
          'answer': 'Relay already uses port 8000.',
          'isError': true,
          'pid': 20,
          'at': '2026-12-18T11:00:05Z',
        },
      ]).sessions(runningPids: {20});

      expect(sessions.map((session) => session.pid), [20, 10]);
      expect(sessions.first.isRunning, isTrue);
      expect(sessions.last.isRunning, isFalse);
      expect(sessions.last.clientName, 'claude-code 2.1.0');
      expect(sessions.first.toolCalls.single.isError, isTrue);
      expect(sessions.first.toolCalls.single.argumentsText, contains('"Shop"'));
      expect(sessions.last.toolCalls.single.toolName, 'list_servers');
    },
  );
}
