import 'package:error_handler_with_result/error_handler_with_result.dart';

/// The MCP server's program isn't where the app looks for it: it hasn't been built.
class McpProgramNotBuiltFailure extends Failure {
  const McpProgramNotBuiltFailure([super.stackTrace = StackTrace.empty]);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'McpProgramNotBuiltFailure';
}
