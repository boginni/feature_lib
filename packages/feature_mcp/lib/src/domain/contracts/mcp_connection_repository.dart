import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/mcp_agent_texts_entity.dart';
import '../entities/mcp_command_enum.dart';
import '../entities/mcp_connection_entity.dart';
import '../entities/mcp_description_entity.dart';
import '../entities/mcp_session_entity.dart';

/// The app's view of its own MCP server: status, what agents read, what they did, and changing it.
abstract interface class McpConnectionRepository {
  Future<Result<McpConnectionEntity>> loadConnection();

  /// Starts the program and asks it, as an agent would.
  Future<Result<McpDescriptionEntity>> loadDescription(
    McpConnectionEntity connection,
  );

  /// Newest first.
  Future<Result<List<McpSessionEntity>>> loadSessions();

  Future<Result<McpAgentTextsEntity>> loadAgentTexts();

  /// Empty goes back to the default.
  Future<Result<void>> saveInstructions(String text);

  /// Empty goes back to the default.
  Future<Result<void>> saveGuide(String text);

  Future<Result<void>> saveHiddenToolNames(Set<String> toolNames);

  /// What the command printed; fails with `McpCommandFailedFailure` when it ends with an error.
  Future<Result<String>> runCommand(McpCommandEnum command);
}
