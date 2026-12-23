import 'package:feature_agent/feature_agent.dart';

class ClaudeSessionFormat {
  const ClaudeSessionFormat();

  LiveAgentSessionEntity? fromJson(
    Map<String, dynamic> json, {
    required int? parentPid,
  }) {
    final pid = json['pid'];
    final sessionId = json['sessionId'];

    if (pid is! int || sessionId is! String) {
      return null;
    }

    final cwd = json['cwd'] as String? ?? '';
    final startedAt = json['startedAt'];

    return LiveAgentSessionEntity(
      pid: pid,
      parentPid: parentPid,
      sessionId: sessionId,
      name: json['name'] as String? ?? sessionId,
      workingDirectory: cwd,
      status: switch (json['status']) {
        'busy' || 'working' || 'thinking' => LiveAgentSessionStatusEnum.busy,
        'waiting' || 'blocked' => LiveAgentSessionStatusEnum.waiting,
        'idle' => LiveAgentSessionStatusEnum.idle,
        _ => LiveAgentSessionStatusEnum.unknown,
      },
      startedAt: startedAt is int
          ? DateTime.fromMillisecondsSinceEpoch(startedAt)
          : null,
    );
  }
}
