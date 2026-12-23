import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:feature_mcp_components/feature_mcp_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMcpConnectionRepository extends Mock
    implements McpConnectionRepository {}

void main() {
  late MockMcpConnectionRepository repository;
  late McpConnectionStore store;
  late McpConnectionController controller;

  const connection = McpConnectionEntity(
    serverName: 'my-app',
    programPath: '/app/build/mcp/bundle/bin/my_app_mcp',
    isProgramBuilt: false,
    registeredCommand: '',
    registerCommand: 'claude mcp add',
    unregisterCommand: 'claude mcp remove',
    buildCommand: 'dart build cli',
    activityFilePath: '/data/activity.jsonl',
    dataFolder: '/data',
  );

  McpAgentTextsEntity agentTexts({Set<String> hiddenToolNames = const {}}) {
    return McpAgentTextsEntity(
      instructions: 'Read the guide.',
      guide: 'The guide.',
      isInstructionsEdited: false,
      isGuideEdited: false,
      hiddenToolNames: hiddenToolNames,
    );
  }

  setUp(() {
    repository = MockMcpConnectionRepository();
    store = McpConnectionStore();
    controller = McpConnectionController(repository, store: store);
    when(
      () => repository.loadConnection(),
    ).thenAnswer((_) async => const Result.success(connection));
    when(
      () => repository.loadSessions(),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repository.loadAgentTexts(),
    ).thenAnswer((_) async => Result.success(agentTexts()));
  });

  test(
    'given a program not built yet '
    'when the page opens '
    'then it shows the status, and the editors hold what agents read',
    () async {
      await controller.init();

      final state = store.state as McpConnectionStoreSuccessState;

      expect(state.description, isA<McpDescriptionUnavailableState>());
      expect(store.instructionsController.text, 'Read the guide.');
      expect(store.guideController.text, 'The guide.');
      verifyNever(() => repository.loadDescription(connection));
    },
  );

  test(
    'given a tool offered to agents '
    'when its switch is turned off '
    'then it is saved as hidden',
    () async {
      when(
        () => repository.saveHiddenToolNames({'deploy'}),
      ).thenAnswer((_) async => const Result.success(null));
      await controller.init();

      await controller.toggleTool('deploy');

      verify(() => repository.saveHiddenToolNames({'deploy'})).called(1);
    },
  );
}
