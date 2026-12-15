import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const linux = FirebaseSdkPlatformFormat(
    platform: TargetPlatform.linux,
    isWeb: false,
  );

  test('given each platform when asking what firebase_auth runs '
      'then only Linux and Fuchsia go without it', () {
    final runsFirebaseSdk = {
      for (final platform in TargetPlatform.values)
        platform: FirebaseSdkPlatformFormat(
          platform: platform,
          isWeb: false,
        ).runsFirebaseSdk,
    };

    expect(runsFirebaseSdk, {
      TargetPlatform.android: true,
      TargetPlatform.iOS: true,
      TargetPlatform.macOS: true,
      TargetPlatform.windows: true,
      TargetPlatform.linux: false,
      TargetPlatform.fuchsia: false,
    });
    expect(
      const FirebaseSdkPlatformFormat(
        platform: TargetPlatform.linux,
        isWeb: true,
      ).runsFirebaseSdk,
      isTrue,
    );
  });

  test('given desktop platforms when asking for phone codes and provider '
      'popups then only mobile and web have them', () {
    final hasMobileFeatures = {
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      ])
        platform: FirebaseSdkPlatformFormat(
          platform: platform,
          isWeb: false,
        ).runsMobileFeatures,
    };

    expect(hasMobileFeatures, {
      TargetPlatform.android: true,
      TargetPlatform.iOS: true,
      TargetPlatform.macOS: false,
      TargetPlatform.windows: false,
    });
  });

  test('given Linux when initializing Firebase '
      'then gives null without reading the options', () async {
    var hasReadOptions = false;

    final firebaseApp = await initializeFirebaseApp(() {
      hasReadOptions = true;

      return const FirebaseOptions(
        apiKey: 'key',
        appId: 'app',
        messagingSenderId: 'sender',
        projectId: 'project',
      );
    }, platform: linux);

    expect(firebaseApp, isNull);
    expect(hasReadOptions, isFalse);
  });

  test('given no Firebase app when creating the adapter '
      'then runs on REST with the stored session', () {
    final adapter = createFirebaseAuthAdapter(
      Dio(),
      InMemoryAuthSessionDatasource(),
      settings: const FirebaseAuthSettingsEntity(apiKey: 'key'),
      platform: const FirebaseSdkPlatformFormat(
        platform: TargetPlatform.android,
        isWeb: false,
      ),
    );

    expect(adapter.session, isA<AuthSessionStore>());
  });
}
