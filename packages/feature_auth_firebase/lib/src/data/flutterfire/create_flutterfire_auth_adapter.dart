import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/contracts/one_time_code_datasource.dart';
import '../../domain/contracts/provider_credential_datasource.dart';
import '../firebase_sdk_platform_format.dart';
import 'flutterfire_account_deletion_auth_repository.dart';
import 'flutterfire_auth_datasource.dart';
import 'flutterfire_email_password_auth_repository.dart';
import 'flutterfire_email_verification_auth_repository.dart';
import 'flutterfire_guest_auth_repository.dart';
import 'flutterfire_password_change_auth_repository.dart';
import 'flutterfire_password_recovery_auth_repository.dart';
import 'flutterfire_profile_auth_repository.dart';
import 'flutterfire_phone_code_auth_repository.dart';
import 'flutterfire_phone_datasource.dart';
import 'flutterfire_provider_auth_repository.dart';
import 'flutterfire_server_code_auth_repository.dart';
import 'flutterfire_session_auth_repository.dart';

AuthAdapter createFlutterFireAuthAdapter(
  FirebaseAuth auth, {
  required FirebaseSdkPlatformFormat platform,
  String Function()? languageCode,
  Map<AuthProviderEnum, ProviderCredentialDatasource> credentialDatasources =
      const {},
  List<AuthProviderEnum> providersSignedInByFirebase = const [],
  OneTimeCodeDatasource? oneTimeCodeDatasource,
  bool signsInWithPhoneCodes = false,
}) {
  final datasource = FlutterFireAuthDatasource(
    auth,
    isWeb: platform.isWeb,
    languageCode: languageCode,
  );
  final usableFirebaseProviders = platform.runsMobileFeatures
      ? providersSignedInByFirebase
      : const <AuthProviderEnum>[];
  final hasProviders =
      credentialDatasources.isNotEmpty || usableFirebaseProviders.isNotEmpty;

  return AuthAdapter(
    session: FlutterFireSessionAuthRepository(datasource),
    emailPassword: FlutterFireEmailPasswordAuthRepository(datasource),
    guest: FlutterFireGuestAuthRepository(datasource),
    accountDeletion: FlutterFireAccountDeletionAuthRepository(datasource),
    profile: FlutterFireProfileAuthRepository(datasource),
    passwordChange: FlutterFirePasswordChangeAuthRepository(datasource),
    passwordRecovery: FlutterFirePasswordRecoveryAuthRepository(datasource),
    emailVerification: FlutterFireEmailVerificationAuthRepository(datasource),
    provider: hasProviders
        ? FlutterFireProviderAuthRepository(
            datasource,
            credentialDatasources: credentialDatasources,
            providersSignedInByFirebase: usableFirebaseProviders,
          )
        : null,
    oneTimeCode: createFlutterFireOneTimeCode(
      auth,
      datasource,
      platform: platform,
      oneTimeCodeDatasource: oneTimeCodeDatasource,
      signsInWithPhoneCodes: signsInWithPhoneCodes,
    ),
  );
}

OneTimeCodeAuthRepository? createFlutterFireOneTimeCode(
  FirebaseAuth auth,
  FlutterFireAuthDatasource datasource, {
  required FirebaseSdkPlatformFormat platform,
  OneTimeCodeDatasource? oneTimeCodeDatasource,
  bool signsInWithPhoneCodes = false,
}) {
  if (oneTimeCodeDatasource != null) {
    return FlutterFireServerCodeAuthRepository(
      datasource,
      oneTimeCodeDatasource,
    );
  }

  final canSendPhoneCodes =
      signsInWithPhoneCodes && platform.runsMobileFeatures;

  if (canSendPhoneCodes == false) {
    return null;
  }

  return FlutterFirePhoneCodeAuthRepository(
    FlutterFirePhoneDatasource(auth, datasource, isWeb: platform.isWeb),
  );
}
