import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/agent_session_status_enum.dart';

abstract interface class AgentRunsRepository {
  /// A session id to start an agent with, or null when the provider picks it.
  String? newSessionId();

  Future<Result<AgentSessionStatusEnum>> status(
    String? sessionId, {
    DateTime? startedAt,
  });

  /// Changes whenever a session starts, stops or changes status.
  Future<Result<String>> fingerprint();
}
