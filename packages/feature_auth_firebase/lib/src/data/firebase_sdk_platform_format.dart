import 'package:flutter/foundation.dart';

/// `firebase_auth` 7.2 runs on Android, iOS, macOS, web and Windows. Phone
/// codes and its own provider sign-in run on Android, iOS and web only.
class FirebaseSdkPlatformFormat {
  const FirebaseSdkPlatformFormat({
    required this.platform,
    required this.isWeb,
  });

  final TargetPlatform platform;
  final bool isWeb;

  bool get runsFirebaseSdk {
    const nativePlatformsWithFirebaseSdk = {
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    };

    return isWeb || nativePlatformsWithFirebaseSdk.contains(platform);
  }

  bool get runsMobileFeatures {
    final isMobile =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;

    return isWeb || isMobile;
  }
}
