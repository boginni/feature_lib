import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import 'claude_cli_datasource.dart';

class ClaudeCommandRepositoryImpl implements AgentCommandRepository {
  const ClaudeCommandRepositoryImpl(this.cliDatasource);

  final ClaudeCliDatasource cliDatasource;

  @override
  Result<AgentCommandEntity> commandOf(StartAgentTerminalParamsEntity params) {
    try {
      return Result.success(
        AgentCommandEntity(
          command: cliDatasource.terminalCommand(params),
          environment: cliDatasource.terminalEnvironment(params),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
