import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/agent_command_entity.dart';
import '../entities/start_agent_terminal_params_entity.dart';

abstract interface class AgentCommandRepository {
  /// The shell command that starts the agent in a terminal.
  Result<AgentCommandEntity> commandOf(StartAgentTerminalParamsEntity params);
}
