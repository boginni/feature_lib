import 'dart:convert';

/// What a tool answers: text for the agent, and whether it is a mistake it should fix.
class McpToolResultEntity {
  const McpToolResultEntity(this.text, {this.isError = false});

  /// Indented JSON, which agents read well.
  McpToolResultEntity.json(Object? json)
    : text = const JsonEncoder.withIndent('  ').convert(json),
      isError = false;

  const McpToolResultEntity.error(this.text) : isError = true;

  final String text;

  final bool isError;

  Map<String, Object?> toJson() {
    return {
      'content': [
        {'type': 'text', 'text': text},
      ],
      'isError': isError,
    };
  }
}
