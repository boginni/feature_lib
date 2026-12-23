import 'package:feature_mcp/src/data/models/mcp_description_model.dart';
import 'package:test/test.dart';

void main() {
  test(
    'given the answers the MCP program gives to the app’s three questions '
    'when they are read '
    'then the instructions, the guide and each tool’s arguments come out',
    () {
      final description = McpDescriptionModel.fromAnswers([
        {
          'id': McpDescriptionModel.initializeRequestId,
          'result': {
            'protocolVersion': '2025-06-18',
            'serverInfo': {'name': 'ec2-manager', 'version': '0.1.0'},
            'instructions': 'Call get_guide first.',
          },
        },
        {
          'id': McpDescriptionModel.toolsRequestId,
          'result': {
            'tools': [
              {
                'name': 'suggest_free_port',
                'description': 'Ports no service uses.',
                'inputSchema': {'type': 'object'},
              },
            ],
          },
        },
        {
          'id': McpDescriptionModel.guideRequestId,
          'result': {
            'content': [
              {'type': 'text', 'text': '# Putting a service on a server'},
            ],
          },
        },
      ]).entity;

      expect(description.serverName, 'ec2-manager');
      expect(description.instructions, 'Call get_guide first.');
      expect(description.guide, startsWith('# Putting a service'));
      expect(description.tools.single.inputSchemaText, contains('"object"'));
    },
  );

  test(
    'given a program that answered only the first question '
    'when the answers are read '
    'then it says which one was missing',
    () {
      final model = McpDescriptionModel.fromAnswers([
        {
          'id': McpDescriptionModel.initializeRequestId,
          'result': <String, Object?>{},
        },
      ]);

      expect(() => model.entity, throwsFormatException);
    },
  );
}
