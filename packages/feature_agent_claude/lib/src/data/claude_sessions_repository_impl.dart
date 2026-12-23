import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_agent/feature_agent.dart';

import 'claude_datasource.dart';
import 'models/transcript_metadata_model.dart';

class ClaudeSessionsRepositoryImpl implements AgentSessionsRepository {
  const ClaudeSessionsRepositoryImpl(this.claudeDatasource);

  final ClaudeDatasource claudeDatasource;

  @override
  Future<Result<List<LiveAgentSessionEntity>>> liveSessions() async {
    try {
      return Result.success(await claudeDatasource.liveSessions());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<List<AgentConversationEntity>>> conversations(
    String folder, {
    required int limit,
    required bool Function(AgentConversationEntity conversation) countsToLimit,
  }) async {
    try {
      final transcripts = await claudeDatasource.projectTranscripts(
        folder,
        limit: limit,
        countsToLimit: (transcript) => countsToLimit(_entityOf(transcript)),
      );

      return Result.success(transcripts.map(_entityOf).toList());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  AgentConversationEntity _entityOf(TranscriptMetadataModel transcript) =>
      AgentConversationEntity(
        sessionId: transcript.sessionId,
        workingDirectory: transcript.cwd,
        name: transcript.customTitle,
        title: transcript.aiTitle,
        firstPrompt: transcript.firstPrompt,
        lastActivityAt: transcript.lastActivityAt,
        contextTokens: transcript.contextTokens,
      );
}
