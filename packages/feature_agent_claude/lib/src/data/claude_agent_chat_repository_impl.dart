import 'dart:isolate';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:feature_agent/feature_agent.dart';
import 'claude_chat_channel.dart';
import 'claude_chat_datasource.dart';
import 'formats/claude_transcript_format.dart';

class ClaudeAgentChatRepositoryImpl implements AgentChatRepository {
  final ClaudeChatDatasource chatDatasource;

  const ClaudeAgentChatRepositoryImpl(this.chatDatasource);

  @override
  Future<Result<List<ChatEventEntity>>> history(String sessionId) async {
    try {
      final datasource = chatDatasource;

      return Result.success(
        await Isolate.run(
          () async => const ClaudeTranscriptFormat().toEvents(
            await datasource.transcriptLines(sessionId),
          ),
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AgentChatChannel>> start(
    StartAgentChatParamsEntity params,
  ) async {
    try {
      final process = await chatDatasource.start(
        workingDirectory: params.workingDirectory,
        addDirectories: params.addDirectories,
        resumeSessionId: params.resumeSessionId,
        isAutoMode: params.permissionMode == ChatPermissionModeEnum.auto,
        model: params.model,
      );

      return Result.success(ClaudeChatChannel(process)..open());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
