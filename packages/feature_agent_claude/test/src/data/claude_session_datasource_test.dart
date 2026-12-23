import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:path/path.dart' as p;
import 'package:feature_agent/feature_agent.dart';
import 'package:feature_agent_claude/src/data/claude_session_datasource.dart';

void main() {
  late Directory claude;
  late ClaudeSessionDatasource datasource;
  final longAgo = DateTime(2026);

  setUp(() {
    claude = Directory.systemTemp.createTempSync('agent_session_test');
    datasource = ClaudeSessionDatasource(claude.path);
  });

  tearDown(() => claude.deleteSync(recursive: true));

  void register(String sessionId, String status) {
    File(p.join(claude.path, 'sessions', '$pid.json'))
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode({'pid': pid, 'sessionId': sessionId, 'status': status}),
      );
  }

  test(
    'given no session id when checking then the agent is untracked',
    () async {
      expect(await datasource.status(null), AgentSessionStatusEnum.untracked);
    },
  );

  test(
    'given a live busy or idle session when checking then it is working or waiting',
    () async {
      register('busy-id', 'busy');
      expect(
        await datasource.status('busy-id'),
        AgentSessionStatusEnum.working,
      );

      register('idle-id', 'idle');
      expect(
        await datasource.status('idle-id'),
        AgentSessionStatusEnum.waiting,
      );
    },
  );

  test(
    'given only a transcript when checking then the agent ended',
    () async {
      File(p.join(claude.path, 'projects', '-p-app', 'gone-id.jsonl'))
        ..createSync(recursive: true)
        ..writeAsStringSync('{}');

      expect(
        await datasource.status('gone-id', startedAt: longAgo),
        AgentSessionStatusEnum.ended,
      );
    },
  );

  test(
    'given no trace of the session when checking then it never started, unless it was started moments ago',
    () async {
      expect(
        await datasource.status('missing-id', startedAt: longAgo),
        AgentSessionStatusEnum.neverStarted,
      );
      expect(
        await datasource.status('missing-id', startedAt: DateTime.now()),
        AgentSessionStatusEnum.working,
      );
    },
  );

  test('given a new session id when generating then it is a v4 uuid', () {
    expect(
      datasource.newSessionId(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });
}
