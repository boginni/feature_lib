import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import 'disposal_safe_notifier.dart';

class AuthSubmissionStore extends ChangeNotifier with DisposalSafeNotifier {
  AuthSubmissionStore();

  bool _isSubmitting = false;
  AuthFailureReasonEnum? _failureReason;

  bool get isSubmitting => _isSubmitting;

  AuthFailureReasonEnum? get failureReason => _failureReason;

  void start() {
    _isSubmitting = true;
    _failureReason = null;
    notifyListeners();
  }

  void succeed() {
    _isSubmitting = false;
    notifyListeners();
  }

  void fail(AuthFailureReasonEnum reason) {
    _isSubmitting = false;
    _failureReason = reason;
    notifyListeners();
  }

  void clearFailure() {
    _failureReason = null;
    notifyListeners();
  }
}
