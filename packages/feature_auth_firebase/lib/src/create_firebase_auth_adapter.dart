import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'data/flutterfire/create_flutterfire_auth_adapter.dart';
import 'data/rest/create_rest_firebase_auth_adapter.dart';
import 'domain/contracts/one_time_code_datasource.dart';
import 'domain/contracts/phone_verification_token_datasource.dart';
import 'domain/contracts/provider_credential_datasource.dart';
import 'domain/entities/firebase_auth_settings_entity.dart';
import 'data/firebase_sdk_platform_format.dart';

/// With the app's [firebaseApp], from [initializeFirebaseApp], everything runs
/// on the official `firebase_auth`. Without it, and always on Linux, where
/// `firebase_auth` doesn't run, it runs on Firebase's REST API with the
/// session in [storage].
AuthAdapter createFirebaseAuthAdapter(
  Dio dio,
  AuthSessionDatasource storage, {
  required FirebaseAuthSettingsEntity settings,
  FirebaseApp? firebaseApp,
  String Function()? languageCode,
  Map<AuthProviderEnum, ProviderCredentialDatasource> credentialDatasources =
      const {},
  List<AuthProviderEnum> providersSignedInByFirebase = const [],
  OneTimeCodeDatasource? oneTimeCodeDatasource,
  bool signsInWithPhoneCodes = false,
  PhoneVerificationTokenDatasource? phoneVerificationTokenDatasource,
  FirebaseSdkPlatformFormat? platform,
}) {
  final platformFormat =
      platform ??
      FirebaseSdkPlatformFormat(platform: defaultTargetPlatform, isWeb: kIsWeb);
  final canUseFirebaseSdk =
      firebaseApp != null && platformFormat.runsFirebaseSdk;

  if (canUseFirebaseSdk) {
    final flutterFireAdapter = createFlutterFireAuthAdapter(
      FirebaseAuth.instanceFor(app: firebaseApp),
      platform: platformFormat,
      languageCode: languageCode,
      credentialDatasources: credentialDatasources,
      providersSignedInByFirebase: providersSignedInByFirebase,
      oneTimeCodeDatasource: oneTimeCodeDatasource,
      signsInWithPhoneCodes:
          signsInWithPhoneCodes || phoneVerificationTokenDatasource != null,
    );

    return flutterFireAdapter.copyWith(isDebugMode: settings.isDebugMode);
  }

  final restAdapter = createRestFirebaseAuthAdapter(
    dio,
    storage,
    settings: settings,
    languageCode: languageCode,
    credentialDatasources: credentialDatasources,
    oneTimeCodeDatasource: oneTimeCodeDatasource,
    phoneVerificationTokenDatasource: phoneVerificationTokenDatasource,
  );

  return restAdapter.copyWith(
    isDebugMode: settings.isDebugMode,
    rememberSession: switch (storage) {
      final RememberSessionAuthRepository rememberSession => rememberSession,
      _ => null,
    },
  );
}

/// Starts Firebase where `firebase_auth` runs, and gives `null` on Linux.
/// [options] is only called there, so `DefaultFirebaseOptions.currentPlatform`,
/// which throws on Linux, can be passed as is.
///
/// With a [name], the app is a separate Firebase app with its own signed-in
/// user, for several accounts on one device (`AuthAccountsRepository`): pass
/// the active account's id. Asking again for a name already started gives
/// back that app.
Future<FirebaseApp?> initializeFirebaseApp(
  FirebaseOptions Function() options, {
  String? name,
  String emulatorHost = '',
  FirebaseSdkPlatformFormat? platform,
}) async {
  final platformFormat =
      platform ??
      FirebaseSdkPlatformFormat(platform: defaultTargetPlatform, isWeb: kIsWeb);

  if (platformFormat.runsFirebaseSdk == false) {
    return null;
  }

  final startedApp = Firebase.apps
      .where((app) => name != null && app.name == name)
      .firstOrNull;

  if (startedApp != null) {
    return startedApp;
  }

  final firebaseApp = await Firebase.initializeApp(
    name: name,
    options: options(),
  );

  if (emulatorHost.isNotEmpty) {
    final portSeparator = emulatorHost.lastIndexOf(':');

    await FirebaseAuth.instanceFor(app: firebaseApp).useAuthEmulator(
      emulatorHost.substring(0, portSeparator),
      int.parse(emulatorHost.substring(portSeparator + 1)),
    );
  }

  return firebaseApp;
}
