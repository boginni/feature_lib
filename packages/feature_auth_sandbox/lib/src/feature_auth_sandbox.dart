import 'package:feature_auth_custom/feature_auth_custom.dart';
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
    accountDeletion: datasource,
    profile: datasource,
    passwordChange: datasource,
  );
}
