import 'dart:io';

import 'package:feature_agent/feature_agent.dart';
import 'package:test/test.dart';

void main() {
  late Directory folder;
  late AgentChatHistoryRepositoryImpl repository;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('feature_agent_test');
    repository = AgentChatHistoryRepositoryImpl(
      AgentChatHistoryDatasource(folder.path),
    );
  });

  tearDown(() => folder.delete(recursive: true));

  test(
    'given a saved record when reading the records then it comes back',
    () async {
      final record = AgentChatRecordEntity(
        sessionId: 's1',
        providerId: 'claude',
        model: 'model-a',
        name: 'Server',
        workingDirectory: '/projects/a',
        startedAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 2),
      );

      await repository.saveRecord(record);
      final records = (await repository.records()).success;

      expect(records.single.name, 'Server');
      expect(records.single.model, 'model-a');
      expect((await repository.recordOf('s1')).success?.providerId, 'claude');
    },
  );

  test(
    'given saved events when paging then the latest page comes first and deltas are skipped',
    () async {
      await repository.appendEvents('s1', [
        const ChatStartedEventEntity(sessionId: 's1', model: 'm'),
        const ChatUserMessageEventEntity('hello'),
        const ChatTextDeltaEventEntity('he'),
        const ChatBlockEventEntity(ChatTextBlockEntity('hi')),
        const ChatTurnFinishedEventEntity(isError: false, contextTokens: 10),
      ]);

      final latest = (await repository.events('s1', limit: 2)).success;
      final earlier = (await repository.events(
        's1',
        end: latest.start,
      )).success;

      expect(latest.start, 2);
      expect(latest.events.first, isA<ChatBlockEventEntity>());
      expect(latest.events.last, isA<ChatTurnFinishedEventEntity>());
      expect(earlier.hasEarlier, isFalse);
      expect(earlier.events.last, isA<ChatUserMessageEventEntity>());
    },
  );

  test('given no history when paging then the page is empty', () async {
    final page = (await repository.events('missing')).success;

    expect(page.events, isEmpty);
  });
}
