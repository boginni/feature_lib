import 'package:feature_mcp/feature_mcp.dart';

import 'mcp_connection_store.dart';
import 'mcp_connection_tab_enum.dart';
import 'mcp_description_state.dart';

class McpConnectionController {
  const McpConnectionController(this.repository, {required this.store});

  final McpConnectionRepository repository;

  final McpConnectionStore store;

  Future<void> init() async {
    store.state = McpConnectionStoreState.loading();
    await refresh(isResettingInstructions: true, isResettingGuide: true);
  }

  /// Reads everything again, keeping what is typed in the editors unless told to reset it.
  Future<void> refresh({
    bool isResettingInstructions = false,
    bool isResettingGuide = false,
  }) async {
    final connectionResult = await repository.loadConnection();

    if (connectionResult.isFailure) {
      store.state = McpConnectionStoreState.failure(connectionResult.failure);
      connectionResult.failure.throwError();
    }

    final connection = connectionResult.success;
    final sessionsResult = await repository.loadSessions();

    if (sessionsResult.isFailure) {
      store.state = McpConnectionStoreState.failure(sessionsResult.failure);
      sessionsResult.failure.throwError();
    }

    final agentTextsResult = await repository.loadAgentTexts();

    if (agentTextsResult.isFailure) {
      store.state = McpConnectionStoreState.failure(agentTextsResult.failure);
      agentTextsResult.failure.throwError();
    }

    final agentTexts = agentTextsResult.success;

    if (isResettingInstructions) {
      store.instructionsController.text = agentTexts.instructions;
    }

    if (isResettingGuide) {
      store.guideController.text = agentTexts.guide;
    }

    final descriptionState = await _describe(connection);

    store.state = McpConnectionStoreState.success(
      connection: connection,
      description: descriptionState,
      sessions: sessionsResult.success,
      agentTexts: agentTexts,
    );

    final isProgramNotBuilt =
        descriptionState is McpDescriptionUnavailableState &&
        descriptionState.failure is McpProgramNotBuiltFailure;

    if (descriptionState is McpDescriptionUnavailableState) {
      if (isProgramNotBuilt) {
        return;
      }

      descriptionState.failure.throwError();
    }
  }

  void selectTab(McpConnectionTabEnum tab) {
    store.selectedTab = tab;
  }

  void selectTool(String toolName) {
    store.selectedToolName = toolName;
  }

  void selectToolCall(McpToolCallEntity toolCall) {
    store.selectedToolCall = toolCall;
  }

  Future<void> saveInstructions() async {
    store.isSavingTexts = true;

    final saveResult = await repository.saveInstructions(
      store.instructionsController.text,
    );

    store.isSavingTexts = false;

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }

    await refresh(isResettingInstructions: true);
  }

  Future<void> resetInstructions() async {
    store.instructionsController.clear();
    await saveInstructions();
  }

  Future<void> saveGuide() async {
    store.isSavingTexts = true;

    final saveResult = await repository.saveGuide(store.guideController.text);

    store.isSavingTexts = false;

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }

    await refresh(isResettingGuide: true);
  }

  Future<void> resetGuide() async {
    store.guideController.clear();
    await saveGuide();
  }

  Future<void> toggleTool(String toolName) async {
    final state = store.state;

    if (state is! McpConnectionStoreSuccessState) {
      return;
    }

    final hiddenToolNames = {...state.agentTexts.hiddenToolNames};
    final wasHidden = hiddenToolNames.remove(toolName);

    if (wasHidden == false) {
      hiddenToolNames.add(toolName);
    }

    final saveResult = await repository.saveHiddenToolNames(hiddenToolNames);

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }

    await refresh();
  }

  Future<void> runCommand(McpCommandEnum command) async {
    store.runningCommand = command;

    final commandResult = await repository.runCommand(command);

    store.runningCommand = null;

    if (commandResult.isFailure) {
      final failure = commandResult.failure;
      final output = failure is McpCommandFailedFailure
          ? failure.output
          : '$failure';

      store.showCommandOutput(output, hasFailed: true);
      await refresh();
      failure.throwError();
    }

    store.showCommandOutput(commandResult.success, hasFailed: false);
    await refresh();
  }

  Future<McpDescriptionState> _describe(McpConnectionEntity connection) async {
    if (connection.isProgramBuilt == false) {
      return const McpDescriptionUnavailableState(McpProgramNotBuiltFailure());
    }

    final descriptionResult = await repository.loadDescription(connection);

    if (descriptionResult.isFailure) {
      return McpDescriptionUnavailableState(descriptionResult.failure);
    }

    return McpDescriptionAvailableState(descriptionResult.success);
  }
}
