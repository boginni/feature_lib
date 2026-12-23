import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import 'claude_session_datasource.dart';

class ClaudeRunsRepositoryImpl implements AgentRunsRepository {
  const ClaudeRunsRepositoryImpl(this.sessionDatasource);

  final ClaudeSessionDatasource sessionDatasource;

  @override
  String? newSessionId() => sessionDatasource.newSessionId();

  @override
  Future<Result<AgentSessionStatusEnum>> status(
    String? sessionId, {
    DateTime? startedAt,
  }) async {
    try {
      return Result.success(
        await sessionDatasource.status(sessionId, startedAt: startedAt),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String>> fingerprint() async {
    try {
      return Result.success(await sessionDatasource.fingerprint());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
