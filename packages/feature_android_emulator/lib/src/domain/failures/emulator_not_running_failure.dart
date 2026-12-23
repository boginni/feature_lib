import 'package:error_handler_with_result/error_handler_with_result.dart';

class EmulatorNotRunningFailure extends Failure {
  const EmulatorNotRunningFailure(this.deviceName, super.stackTrace);

  final String deviceName;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'EmulatorNotRunningFailure: $deviceName';
}
