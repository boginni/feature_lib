import 'dart:math';

import 'package:feature_auth/feature_auth.dart';

/// What the offline server remembers between requests.
class SandboxAuthStore {
  final random = Random();
  final userIdsByResetCode = <String, String>{};
  final userIdsByVerificationCode = <String, String>{};
  final destinationsByChallengeId = <String, String>{};

  AuthFailureReasonEnum? nextFailureReason;
}
