import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

import 'data/firebase_auth_datasource.dart';
import 'data/firebase_auth_tokens_source.dart';
import 'data/firebase_email_password_auth.dart';
import 'data/firebase_email_verification_auth.dart';
import 'data/firebase_guest_auth.dart';
import 'data/firebase_password_recovery_auth.dart';
import 'data/firebase_phone_code_auth.dart';
import 'data/firebase_provider_auth.dart';
import 'data/firebase_server_code_auth.dart';
import 'domain/contracts/one_time_code_server.dart';
import 'domain/contracts/phone_verification_token_source.dart';
import 'domain/contracts/provider_credential_source.dart';
import 'domain/entities/firebase_auth_settings_entity.dart';

abstract final class FirebaseAuthAdapter {
  static AuthAdapter create(
    Dio dio,
    AuthSessionStorage storage, {
    required FirebaseAuthSettingsEntity settings,
    String Function()? languageCode,
    Map<AuthProviderEnum, ProviderCredentialSource> credentialSources =
        const {},
    OneTimeCodeServer? oneTimeCodeServer,
    PhoneVerificationTokenSource? phoneVerificationTokenSource,
  }) {
    final datasource = FirebaseAuthDatasource(
      dio,
      settings: settings,
      languageCode: languageCode,
    );
    final session = StoredAuthSession(
      storage,
      FirebaseAuthTokensSource(datasource),
    );

    return AuthAdapter(
      session: session,
      emailPassword: FirebaseEmailPasswordAuth(datasource, session),
      guest: FirebaseGuestAuth(datasource, session),
      passwordRecovery: FirebasePasswordRecoveryAuth(datasource),
      emailVerification: FirebaseEmailVerificationAuth(datasource, session),
      provider: credentialSources.isEmpty
          ? null
          : FirebaseProviderAuth(
              datasource,
              session,
              credentialSources: credentialSources,
            ),
      oneTimeCode: switch ((oneTimeCodeServer, phoneVerificationTokenSource)) {
        (final OneTimeCodeServer server, _) => FirebaseServerCodeAuth(
          datasource,
          session,
          server,
        ),
        (_, final PhoneVerificationTokenSource tokenSource) =>
          FirebasePhoneCodeAuth(datasource, session, tokenSource),
        _ => null,
      },
    );
  }
}
