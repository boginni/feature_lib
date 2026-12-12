import 'package:custom_auth_adapter/custom_auth_adapter.dart';
import 'package:feature_auth/feature_auth.dart';

import 'data/sandbox_auth_backend.dart';

abstract final class SandboxAuthAdapter {
  static AuthAdapter create(
    AuthSessionStorage sessionStorage,
    SandboxAuthBackend backend,
  ) {
    return CustomAuthAdapter.create(
      sessionStorage,
      backend,
      emailPassword: backend,
      guest: backend,
      passwordRecovery: backend,
      emailVerification: backend,
      oneTimeCode: backend,
      provider: backend,
    );
  }
}
