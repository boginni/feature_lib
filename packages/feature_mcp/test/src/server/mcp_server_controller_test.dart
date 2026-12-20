import 'dart:convert';

import 'package:feature_mcp/feature_mcp.dart';
import 'package:test/test.dart';

class _EchoToolController extends McpToolController {
  const _EchoToolController();

  @override
  String get name => 'echo';

  @override
  String get description => 'Answers its text.';

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    return McpToolResultEntity(requiredText(arguments, 'text'));
  }
}

Map<String, Object?> _map(Object? value) => value! as Map<String, Object?>;

void main() {
  final server = McpServerController(
    const StdioDatasource(),
    const McpActivityDatasource.off(),
    tools: [const _EchoToolController().tool],
    instructions: 'Read the guide first.',
    serverName: 'test-server',
  );

  Future<Map<String, Object?>?> send(Map<String, Object?> request) {
    return server.responseTo(jsonEncode(request));
  }

  test(
    'given initialize when answered then it carries the instructions and the protocol asked',
    () async {
      final response = await send({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'initialize',
        'params': {'protocolVersion': '2025-03-26'},
      });
      final result = _map(response!['result']);

      expect(result['instructions'], 'Read the guide first.');
      expect(result['protocolVersion'], '2025-03-26');
      expect(_map(result['serverInfo'])['name'], 'test-server');
    },
  );

  test(
    'given a notification when answered then nothing is sent back',
    () async {
      final response = await send({
        'jsonrpc': '2.0',
        'method': 'notifications/initialized',
      });

      expect(response, isNull);
    },
  );

  test(
    'given tools/list when answered then each tool has its schema',
    () async {
      final response = await send({
        'jsonrpc': '2.0',
        'id': 2,
        'method': 'tools/list',
      });
      final tools = _map(response!['result'])['tools']! as List;

      expect(tools.single, {
        'name': 'echo',
        'description': 'Answers its text.',
        'inputSchema': {'type': 'object', 'properties': <String, Object?>{}},
      });
    },
  );

  test(
    'given a tool call with its argument when answered then the text comes back',
    () async {
      final response = await send({
        'jsonrpc': '2.0',
        'id': 3,
        'method': 'tools/call',
        'params': {
          'name': 'echo',
          'arguments': {'text': ' hello '},
        },
      });
      final result = _map(response!['result']);

      expect(result['isError'], false);
      expect((result['content']! as List).single, {
        'type': 'text',
        'text': 'hello',
      });
    },
  );

  test(
    'given a tool call without its argument when answered then it is an error the agent reads',
    () async {
      final response = await send({
        'jsonrpc': '2.0',
        'id': 4,
        'method': 'tools/call',
        'params': {'name': 'echo'},
      });
      final result = _map(response!['result']);

      expect(result['isError'], true);
    },
  );

  test(
    'given an unknown method or a broken line when answered then JSON-RPC errors come back',
    () async {
      final unknown = await send({'jsonrpc': '2.0', 'id': 5, 'method': 'nope'});
      final broken = await server.responseTo('{not json');

      expect(_map(unknown!['error'])['code'], -32601);
      expect(_map(broken!['error'])['code'], -32700);
    },
  );
}
