import '../entities/mcp_tool_entity.dart';
import '../entities/mcp_tool_result_entity.dart';
import '../entities/mcp_tool_exception.dart';

/// One tool as a class: its name, what the agent reads, its arguments' schema and its answer.
abstract class McpToolController {
  const McpToolController();

  String get name;

  String get description;

  /// No arguments by default.
  Map<String, Object?> get inputSchema {
    return const {'type': 'object', 'properties': <String, Object?>{}};
  }

  /// Throws [McpToolException] when the arguments can't be used.
  Future<McpToolResultEntity> call(Map<String, Object?> arguments);

  McpToolEntity get tool {
    return McpToolEntity(
      name: name,
      description: description,
      inputSchema: inputSchema,
      answer: call,
    );
  }

  /// A required text argument, trimmed; a missing or empty one throws [McpToolException].
  String requiredText(Map<String, Object?> arguments, String argumentName) {
    final argument = arguments[argumentName];
    final text = argument is String ? argument.trim() : '';

    if (text.isEmpty) {
      throw McpToolException('"$argumentName" is required and must be text.');
    }

    return text;
  }
}
