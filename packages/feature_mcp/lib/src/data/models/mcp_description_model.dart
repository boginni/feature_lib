import 'dart:convert';

import '../../domain/entities/mcp_description_entity.dart';
import '../../domain/entities/mcp_tool_info_entity.dart';

/// What the MCP program answered to `initialize`, `tools/list` and `get_guide`, by request id.
class McpDescriptionModel {
  const McpDescriptionModel(this.answersById);

  /// The answers, keyed by the id of the request they answer.
  factory McpDescriptionModel.fromAnswers(
    List<Map<String, Object?>> answers,
  ) {
    final numberedAnswers = answers.where((answer) => answer['id'] is int);

    return McpDescriptionModel({
      for (final answer in numberedAnswers) answer['id']! as int: answer,
    });
  }

  static const initializeRequestId = 1;

  static const toolsRequestId = 2;

  static const guideRequestId = 3;

  final Map<int, Map<String, Object?>> answersById;

  static List<Map<String, Object?>> requests({
    required String clientName,
    required String protocolVersion,
  }) {
    return [
      {
        'jsonrpc': '2.0',
        'id': initializeRequestId,
        'method': 'initialize',
        'params': {
          'protocolVersion': protocolVersion,
          'capabilities': const <String, Object?>{},
          'clientInfo': {'name': clientName, 'version': ''},
        },
      },
      {'jsonrpc': '2.0', 'method': 'notifications/initialized'},
      {'jsonrpc': '2.0', 'id': toolsRequestId, 'method': 'tools/list'},
      {
        'jsonrpc': '2.0',
        'id': guideRequestId,
        'method': 'tools/call',
        'params': {'name': 'get_guide', 'arguments': const <String, Object?>{}},
      },
    ];
  }

  McpDescriptionEntity get entity {
    final initializeResult = _resultOf(initializeRequestId);
    final serverInfo = initializeResult['serverInfo'];
    final serverInfoMap = serverInfo is Map<String, Object?>
        ? serverInfo
        : const <String, Object?>{};
    final tools = _resultOf(toolsRequestId)['tools'];
    final guideContent = _resultOf(guideRequestId)['content'];
    final firstGuideContent = guideContent is List && guideContent.isNotEmpty
        ? guideContent.first
        : null;
    final guideText = firstGuideContent is Map<String, Object?>
        ? firstGuideContent['text'] as String? ?? ''
        : '';

    return McpDescriptionEntity(
      serverName: serverInfoMap['name'] as String? ?? '',
      serverVersion: serverInfoMap['version'] as String? ?? '',
      protocolVersion: initializeResult['protocolVersion'] as String? ?? '',
      instructions: initializeResult['instructions'] as String? ?? '',
      guide: guideText,
      tools: [
        if (tools is List)
          for (final tool in tools.whereType<Map<String, Object?>>())
            McpToolInfoEntity(
              name: tool['name'] as String? ?? '',
              description: tool['description'] as String? ?? '',
              inputSchemaText: const JsonEncoder.withIndent(
                '  ',
              ).convert(tool['inputSchema'] ?? const <String, Object?>{}),
            ),
      ],
    );
  }

  /// Throws when the program didn't answer [requestId], or answered with an error.
  Map<String, Object?> _resultOf(int requestId) {
    final answer = answersById[requestId];
    final result = answer?['result'];

    if (result is! Map<String, Object?>) {
      throw FormatException(
        'The MCP program gave no answer to request $requestId: ${answer?['error'] ?? 'nothing'}',
      );
    }

    return result;
  }
}
