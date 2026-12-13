import 'package:custom_auth_adapter/custom_auth_adapter.dart';
import 'package:feature_auth/feature_auth.dart';

import 'data/sandbox_auth_datasource.dart';

AuthAdapter createSandboxAuthAdapter(
  AuthSessionDatasource sessionStorage,
  SandboxAuthDatasource datasource,
) {
  return createCustomAuthAdapter(
    sessionStorage,
    datasource,
    emailPassword: datasource,
    guest: datasource,
    passwordRecovery: datasource,
    emailVerification: datasource,
    oneTimeCode: datasource,
    provider: datasource,
  );
}
