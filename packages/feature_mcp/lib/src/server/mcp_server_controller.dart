import 'dart:convert';

import '../data/mcp_activity_datasource.dart';
import '../data/stdio_datasource.dart';
import '../domain/entities/mcp_tool_entity.dart';
import '../domain/entities/mcp_tool_exception.dart';
import '../domain/entities/mcp_tool_result_entity.dart';

/// The Model Context Protocol over standard input and output: JSON-RPC 2.0, one message per line.
class McpServerController {
  const McpServerController(
    this.stdio,
    this.activity, {
    required this.tools,
    required this.instructions,
    required this.serverName,
    this.serverVersion = '0.1.0',
    this.defaultProtocolVersion = '2025-06-18',
  });

  final StdioDatasource stdio;

  final McpActivityDatasource activity;

  final List<McpToolEntity> tools;

  /// What the client shows the agent before it calls anything.
  final String instructions;

  final String serverName;

  final String serverVersion;

  /// Answered when the client doesn't say which it speaks.
  final String defaultProtocolVersion;

  /// Until the client closes standard input.
  Future<void> run() async {
    await for (final line in stdio.inputLines) {
      if (line.trim().isEmpty) {
        continue;
      }

      final response = await responseTo(line);

      if (response != null) {
        stdio.writeLine(jsonEncode(response));
      }
    }
  }

  /// Null for a notification, which gets no answer.
  Future<Map<String, Object?>?> responseTo(String line) async {
    final Object? decoded;

    try {
      decoded = jsonDecode(line);
    } on FormatException catch (formatError) {
      return _errorResponse(
        null,
        -32700,
        'Parse error: ${formatError.message}',
      );
    }

    if (decoded is! Map<String, Object?>) {
      return _errorResponse(null, -32600, 'Invalid request: not an object');
    }

    final requestId = decoded['id'];
    final method = decoded['method'] as String? ?? '';
    final params = decoded['params'] as Map<String, Object?>? ?? const {};

    if (requestId == null) {
      return null;
    }

    switch (method) {
      case 'initialize':
        await activity.recordSessionStart(clientName: _clientNameIn(params));

        return _resultResponse(requestId, {
          'protocolVersion':
              params['protocolVersion'] as String? ?? defaultProtocolVersion,
          'capabilities': {
            'tools': {'listChanged': false},
          },
          'serverInfo': {'name': serverName, 'version': serverVersion},
          'instructions': instructions,
        });
      case 'ping':
        return _resultResponse(requestId, const <String, Object?>{});
      case 'tools/list':
        return _resultResponse(requestId, {
          'tools': [for (final tool in tools) tool.toJson()],
        });
      case 'tools/call':
        final toolResult = await _callTool(params);

        return _resultResponse(requestId, toolResult.toJson());
      default:
        return _errorResponse(requestId, -32601, 'Unknown method: $method');
    }
  }

  Future<McpToolResultEntity> _callTool(Map<String, Object?> params) async {
    final toolName = params['name'] as String? ?? '';
    final arguments = params['arguments'] as Map<String, Object?>? ?? const {};
    final tool = tools.where((tool) => tool.name == toolName).firstOrNull;

    if (tool == null) {
      return McpToolResultEntity.error('No tool is named "$toolName".');
    }

    final McpToolResultEntity toolResult;

    try {
      toolResult = await tool.answer(arguments);
    } on McpToolException catch (toolError) {
      return _recordedToolCall(
        toolName,
        arguments,
        McpToolResultEntity.error(toolError.message),
      );
    } catch (unexpectedError, stackTrace) {
      stdio.writeLog('$toolName failed: $unexpectedError\n$stackTrace');

      return _recordedToolCall(
        toolName,
        arguments,
        McpToolResultEntity.error('$toolName failed: $unexpectedError'),
      );
    }

    return _recordedToolCall(toolName, arguments, toolResult);
  }

  Future<McpToolResultEntity> _recordedToolCall(
    String toolName,
    Map<String, Object?> arguments,
    McpToolResultEntity toolResult,
  ) async {
    await activity.recordToolCall(
      toolName: toolName,
      arguments: arguments,
      answerText: toolResult.text,
      isError: toolResult.isError,
    );

    return toolResult;
  }

  /// `claude-code 2.1.0`, from the client's `clientInfo`.
  String _clientNameIn(Map<String, Object?> params) {
    final clientInfo = params['clientInfo'];

    if (clientInfo is! Map<String, Object?>) {
      return '';
    }

    final name = clientInfo['name'] as String? ?? '';
    final version = clientInfo['version'] as String? ?? '';

    return [name, version].where((part) => part.isNotEmpty).join(' ');
  }

  Map<String, Object?> _resultResponse(Object requestId, Object result) {
    return {'jsonrpc': '2.0', 'id': requestId, 'result': result};
  }

  Map<String, Object?> _errorResponse(
    Object? requestId,
    int code,
    String message,
  ) {
    return {
      'jsonrpc': '2.0',
      'id': requestId,
      'error': {'code': code, 'message': message},
    };
  }
}
