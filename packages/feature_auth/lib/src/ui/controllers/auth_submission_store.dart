import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import 'disposal_safe_notifier.dart';

class AuthSubmissionStore extends ChangeNotifier with DisposalSafeNotifier {
  AuthSubmissionStore();

  bool _isSubmitting = false;
  AuthFailureReasonEnum? _failureReason;
  String _failureDetail = '';

  bool get isSubmitting => _isSubmitting;

  AuthFailureReasonEnum? get failureReason => _failureReason;

  /// The failure in full, only in debug mode (`AuthAdapter.isDebugMode`); empty otherwise.
  String get failureDetail => _failureDetail;

  void start() {
    _isSubmitting = true;
    _failureReason = null;
    _failureDetail = '';
    notifyListeners();
  }

  void succeed() {
    _isSubmitting = false;
    notifyListeners();
  }

  void fail(AuthFailureReasonEnum reason, {String detail = ''}) {
    _isSubmitting = false;
    _failureReason = reason;
    _failureDetail = detail;
    notifyListeners();
  }

  void clearFailure() {
    _failureReason = null;
    _failureDetail = '';
    notifyListeners();
  }
}
