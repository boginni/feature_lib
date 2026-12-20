import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_account_deletion_auth_repository.dart';
import 'firebase_auth_datasource.dart';
import 'firebase_auth_tokens_datasource.dart';
import 'firebase_email_password_auth_repository.dart';
import 'firebase_email_verification_auth_repository.dart';
import 'firebase_guest_auth_repository.dart';
import 'firebase_password_change_auth_repository.dart';
import 'firebase_password_recovery_auth_repository.dart';
import 'firebase_phone_code_auth_repository.dart';
import 'firebase_profile_auth_repository.dart';
import 'firebase_provider_auth_repository.dart';
import 'firebase_server_code_auth_repository.dart';
import '../../domain/contracts/one_time_code_datasource.dart';
import '../../domain/contracts/phone_verification_token_datasource.dart';
import '../../domain/contracts/provider_credential_datasource.dart';
import '../../domain/entities/firebase_auth_settings_entity.dart';

AuthAdapter createRestFirebaseAuthAdapter(
  Dio dio,
  AuthSessionDatasource storage, {
  required FirebaseAuthSettingsEntity settings,
  String Function()? languageCode,
  Map<AuthProviderEnum, ProviderCredentialDatasource> credentialDatasources =
      const {},
  OneTimeCodeDatasource? oneTimeCodeDatasource,
  PhoneVerificationTokenDatasource? phoneVerificationTokenDatasource,
}) {
  final datasource = FirebaseAuthDatasource(
    dio,
    settings: settings,
    languageCode: languageCode,
  );
  final session = AuthSessionStore(
    storage,
    FirebaseAuthTokensDatasource(datasource),
  );

  return AuthAdapter(
    session: session,
    emailPassword: FirebaseEmailPasswordAuthRepository(datasource, session),
    guest: FirebaseGuestAuthRepository(datasource, session),
    accountDeletion: FirebaseAccountDeletionAuthRepository(datasource, session),
    profile: FirebaseProfileAuthRepository(datasource, session),
    passwordChange: FirebasePasswordChangeAuthRepository(datasource, session),
    passwordRecovery: FirebasePasswordRecoveryAuthRepository(datasource),
    emailVerification: FirebaseEmailVerificationAuthRepository(
      datasource,
      session,
    ),
    provider: credentialDatasources.isEmpty
        ? null
        : FirebaseProviderAuthRepository(
            datasource,
            session,
            credentialDatasources: credentialDatasources,
          ),
    oneTimeCode: _createRestOneTimeCode(
      datasource,
      session,
      oneTimeCodeDatasource: oneTimeCodeDatasource,
      phoneVerificationTokenDatasource: phoneVerificationTokenDatasource,
    ),
  );
}

OneTimeCodeAuthRepository? _createRestOneTimeCode(
  FirebaseAuthDatasource datasource,
  AuthSessionStore session, {
  OneTimeCodeDatasource? oneTimeCodeDatasource,
  PhoneVerificationTokenDatasource? phoneVerificationTokenDatasource,
}) {
  if (oneTimeCodeDatasource != null) {
    return FirebaseServerCodeAuthRepository(
      datasource,
      session,
      oneTimeCodeDatasource,
    );
  }

  if (phoneVerificationTokenDatasource != null) {
    return FirebasePhoneCodeAuthRepository(
      datasource,
      session,
      phoneVerificationTokenDatasource,
    );
  }

  return null;
}
