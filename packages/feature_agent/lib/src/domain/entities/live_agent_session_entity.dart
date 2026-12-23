import 'live_agent_session_status_enum.dart';

class LiveAgentSessionEntity {
  final int pid;
  final int? parentPid;
  final String sessionId;
  final String name;
  final String workingDirectory;
  final LiveAgentSessionStatusEnum status;
  final DateTime? startedAt;

  const LiveAgentSessionEntity({
    required this.pid,
    required this.sessionId,
    required this.name,
    required this.workingDirectory,
    required this.status,
    this.parentPid,
    this.startedAt,
  });
}
