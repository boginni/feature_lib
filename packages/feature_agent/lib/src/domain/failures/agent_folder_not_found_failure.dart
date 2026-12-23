import 'package:error_handler_with_result/error_handler_with_result.dart';

class AgentFolderNotFoundFailure extends Failure {
  const AgentFolderNotFoundFailure(this.path, super.stackTrace);

  final String path;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'AgentFolderNotFoundFailure: $path';
}
