import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_mcp/feature_mcp.dart';

/// What the program tells agents, when the app could ask it.
sealed class McpDescriptionState {
  const McpDescriptionState();
}

class McpDescriptionAvailableState extends McpDescriptionState {
  const McpDescriptionAvailableState(this.description);

  final McpDescriptionEntity description;
}

class McpDescriptionUnavailableState extends McpDescriptionState {
  const McpDescriptionUnavailableState(this.failure);

  final Failure failure;
}
