import 'package:error_handler_with_result/error_handler_with_result.dart';

class EmulatorNotGivenFailure extends Failure {
  const EmulatorNotGivenFailure(super.stackTrace);

  @override
  bool get isFatal => false;

  @override
  String toString() => 'EmulatorNotGivenFailure';
}
