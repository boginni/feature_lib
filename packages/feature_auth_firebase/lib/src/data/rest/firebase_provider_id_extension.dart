import 'package:feature_auth/feature_auth.dart';

extension FirebaseProviderIdExtension on AuthProviderEnum {
  String get firebaseId {
    return switch (this) {
      AuthProviderEnum.google => 'google.com',
      AuthProviderEnum.apple => 'apple.com',
      AuthProviderEnum.facebook => 'facebook.com',
      AuthProviderEnum.github => 'github.com',
      AuthProviderEnum.microsoft => 'microsoft.com',
    };
  }
}
