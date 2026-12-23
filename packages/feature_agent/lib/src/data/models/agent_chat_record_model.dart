import '../../domain/entities/agent_chat_record_entity.dart';

class AgentChatRecordModel {
  const AgentChatRecordModel();

  Map<String, Object?> toJson(AgentChatRecordEntity record) => {
    'sessionId': record.sessionId,
    'providerId': record.providerId,
    'model': record.model,
    'name': record.name,
    'workingDirectory': record.workingDirectory,
    'startedAt': record.startedAt.toIso8601String(),
    'updatedAt': record.updatedAt.toIso8601String(),
  };

  AgentChatRecordEntity? fromJson(Map<String, dynamic> json) {
    final sessionId = json['sessionId'];
    final startedAt = DateTime.tryParse(json['startedAt'] as String? ?? '');

    if (sessionId is! String || sessionId.isEmpty || startedAt == null) {
      return null;
    }

    return AgentChatRecordEntity(
      sessionId: sessionId,
      providerId: json['providerId'] as String? ?? '',
      model: json['model'] as String? ?? '',
      name: json['name'] as String? ?? '',
      workingDirectory: json['workingDirectory'] as String? ?? '',
      startedAt: startedAt,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? startedAt,
    );
  }
}
