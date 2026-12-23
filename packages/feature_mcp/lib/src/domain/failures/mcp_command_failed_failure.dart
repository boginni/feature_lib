import 'package:error_handler_with_result/error_handler_with_result.dart';

/// A build or registration command ended with an error; [output] is what it printed.
class McpCommandFailedFailure extends Failure {
  const McpCommandFailedFailure(
    this.output, [
    super.stackTrace = StackTrace.empty,
  ]);

  final String output;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'McpCommandFailedFailure: $output';
}
