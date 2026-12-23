/// What the app lets the user change about what agents get, without rebuilding the program.
class McpAgentTextsEntity {
  const McpAgentTextsEntity({
    required this.instructions,
    required this.guide,
    required this.isInstructionsEdited,
    required this.isGuideEdited,
    required this.hiddenToolNames,
  });

  final String instructions;

  final String guide;

  /// False while it is the app's default.
  final bool isInstructionsEdited;

  final bool isGuideEdited;

  /// Tools agents aren't offered.
  final Set<String> hiddenToolNames;
}
