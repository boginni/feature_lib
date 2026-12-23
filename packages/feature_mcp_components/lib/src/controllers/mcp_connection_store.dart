import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'mcp_connection_tab_enum.dart';
import 'mcp_description_state.dart';

class McpConnectionStore extends ChangeNotifier
    implements ValueListenable<McpConnectionStoreState> {
  McpConnectionStoreState _state = McpConnectionStoreState.initial();

  McpConnectionStoreState get state => _state;

  set state(McpConnectionStoreState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  McpConnectionStoreState get value => _state;

  McpConnectionTabEnum _selectedTab = McpConnectionTabEnum.status;

  McpConnectionTabEnum get selectedTab => _selectedTab;

  set selectedTab(McpConnectionTabEnum tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  /// Empty shows the first tool.
  String _selectedToolName = '';

  String get selectedToolName => _selectedToolName;

  set selectedToolName(String toolName) {
    _selectedToolName = toolName;
    notifyListeners();
  }

  McpToolCallEntity? _selectedToolCall;

  /// Null until one is chosen in Activity.
  McpToolCallEntity? get selectedToolCall => _selectedToolCall;

  set selectedToolCall(McpToolCallEntity? toolCall) {
    _selectedToolCall = toolCall;
    notifyListeners();
  }

  final instructionsController = TextEditingController();

  final guideController = TextEditingController();

  bool _isSavingTexts = false;

  bool get isSavingTexts => _isSavingTexts;

  set isSavingTexts(bool isSaving) {
    _isSavingTexts = isSaving;
    notifyListeners();
  }

  McpCommandEnum? _runningCommand;

  /// Null while none runs.
  McpCommandEnum? get runningCommand => _runningCommand;

  set runningCommand(McpCommandEnum? command) {
    _runningCommand = command;
    notifyListeners();
  }

  String _commandOutput = '';

  /// What the last command printed; empty before one ran.
  String get commandOutput => _commandOutput;

  bool _hasCommandFailed = false;

  bool get hasCommandFailed => _hasCommandFailed;

  void showCommandOutput(String output, {required bool hasFailed}) {
    _commandOutput = output;
    _hasCommandFailed = hasFailed;
    notifyListeners();
  }

  @override
  void dispose() {
    instructionsController.dispose();
    guideController.dispose();
    super.dispose();
  }
}

sealed class McpConnectionStoreState {
  const McpConnectionStoreState();

  factory McpConnectionStoreState.initial() = McpConnectionStoreInitialState;

  factory McpConnectionStoreState.loading() = McpConnectionStoreLoadingState;

  factory McpConnectionStoreState.success({
    required McpConnectionEntity connection,
    required McpDescriptionState description,
    required List<McpSessionEntity> sessions,
    required McpAgentTextsEntity agentTexts,
  }) = McpConnectionStoreSuccessState;

  factory McpConnectionStoreState.failure(Failure failure) =
      McpConnectionStoreFailureState;
}

class McpConnectionStoreInitialState extends McpConnectionStoreState {
  const McpConnectionStoreInitialState();
}

class McpConnectionStoreLoadingState extends McpConnectionStoreState {
  const McpConnectionStoreLoadingState();
}

class McpConnectionStoreSuccessState extends McpConnectionStoreState {
  const McpConnectionStoreSuccessState({
    required this.connection,
    required this.description,
    required this.sessions,
    required this.agentTexts,
  });

  final McpConnectionEntity connection;

  final McpDescriptionState description;

  /// Newest first.
  final List<McpSessionEntity> sessions;

  final McpAgentTextsEntity agentTexts;

  int get runningSessionCount {
    return sessions.where((session) => session.isRunning).length;
  }
}

class McpConnectionStoreFailureState extends McpConnectionStoreState {
  const McpConnectionStoreFailureState(this.failure);

  final Failure failure;
}
