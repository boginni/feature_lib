import '../domain/contracts/mcp_tool_controller.dart';
import '../domain/entities/mcp_tool_result_entity.dart';

/// The `get_guide` tool every server built from settings offers: the guide, as edited in the app.
class McpGuideToolController extends McpToolController {
  const McpGuideToolController(this.guide, {required this.description});

  final String guide;

  @override
  String get name => 'get_guide';

  @override
  final String description;

  @override
  Future<McpToolResultEntity> call(Map<String, Object?> arguments) async {
    return McpToolResultEntity(guide);
  }
}
