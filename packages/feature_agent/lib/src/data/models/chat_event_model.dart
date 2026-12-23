import '../../domain/entities/chat_block_entity.dart';
import '../../domain/entities/chat_event_entity.dart';

/// How a chat's events are saved, one JSON object per line. Streaming deltas,
/// permission prompts and the process closing aren't history and are skipped.
class ChatEventModel {
  const ChatEventModel();

  Map<String, Object?>? toJson(ChatEventEntity event) => switch (event) {
    ChatStartedEventEntity(:final sessionId, :final model) => {
      'type': 'started',
      'sessionId': sessionId,
      'model': model,
    },
    ChatUserMessageEventEntity(:final text) => {'type': 'user', 'text': text},
    ChatBlockEventEntity(block: ChatTextBlockEntity(:final text)) => {
      'type': 'text',
      'text': text,
    },
    ChatBlockEventEntity(
      block: ChatToolUseBlockEntity(
        :final id,
        :final toolName,
        :final summary,
        :final input,
      ),
    ) =>
      {
        'type': 'tool_use',
        'id': id,
        'toolName': toolName,
        'summary': summary,
        'input': input,
      },
    ChatToolResultEventEntity(
      :final toolUseId,
      :final content,
      :final isError,
    ) =>
      {
        'type': 'tool_result',
        'toolUseId': toolUseId,
        'content': content,
        'isError': isError,
      },
    ChatTurnFinishedEventEntity(
      :final isError,
      :final errorMessage,
      :final contextTokens,
    ) =>
      {
        'type': 'turn_finished',
        'isError': isError,
        'errorMessage': errorMessage,
        'contextTokens': contextTokens,
      },
    ChatTextDeltaEventEntity() ||
    ChatPermissionRequestEventEntity() ||
    ChatClosedEventEntity() => null,
  };

  ChatEventEntity? fromJson(Map<String, dynamic> json) {
    String text(String field) => json[field] as String? ?? '';

    return switch (json['type']) {
      'started' => ChatStartedEventEntity(
        sessionId: text('sessionId'),
        model: text('model'),
      ),
      'user' => ChatUserMessageEventEntity(text('text')),
      'text' => ChatBlockEventEntity(ChatTextBlockEntity(text('text'))),
      'tool_use' => ChatBlockEventEntity(
        ChatToolUseBlockEntity(
          id: text('id'),
          toolName: text('toolName'),
          summary: text('summary'),
          input: switch (json['input']) {
            final Map<String, dynamic> input => input,
            _ => const {},
          },
        ),
      ),
      'tool_result' => ChatToolResultEventEntity(
        toolUseId: text('toolUseId'),
        content: text('content'),
        isError: json['isError'] == true,
      ),
      'turn_finished' => ChatTurnFinishedEventEntity(
        isError: json['isError'] == true,
        errorMessage: json['errorMessage'] as String?,
        contextTokens: (json['contextTokens'] as num?)?.toInt(),
      ),
      _ => null,
    };
  }
}
