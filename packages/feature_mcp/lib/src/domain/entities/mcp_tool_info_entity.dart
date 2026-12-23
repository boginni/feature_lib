/// One tool the MCP server offers agents, as they receive it.
class McpToolInfoEntity {
  const McpToolInfoEntity({
    required this.name,
    required this.description,
    required this.inputSchemaText,
  });

  final String name;

  final String description;

  /// The JSON schema of its arguments, indented.
  final String inputSchemaText;
}
