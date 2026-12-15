import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FlutterFireUserFormat {
  const FlutterFireUserFormat();

  AuthUserEntity? toEntityOrNull(User? user) {
    return user == null ? null : toEntity(user);
  }

  AuthUserEntity toEntity(User user) {
    return AuthUserEntity(
      id: user.uid,
      email: user.email ?? '',
      phoneNumber: user.phoneNumber ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL ?? '',
      isEmailVerified: user.emailVerified,
      isGuest: user.isAnonymous,
    );
  }
}
