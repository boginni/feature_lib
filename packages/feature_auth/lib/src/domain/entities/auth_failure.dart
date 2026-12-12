import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'auth_failure_reason_enum.dart';

class AuthFailure extends Failure {
  const AuthFailure(this.reason, super.stackTrace, {this.detail = ''});

  final AuthFailureReasonEnum reason;
  final String detail;

  bool get endsSession =>
      reason == AuthFailureReasonEnum.sessionExpired ||
      reason == AuthFailureReasonEnum.userDisabled;

  @override
  bool get isFatal =>
      reason == AuthFailureReasonEnum.unknown ||
      reason == AuthFailureReasonEnum.methodNotEnabled;

  @override
  String toString() => 'AuthFailure(${reason.name}): $detail';
}
