import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/provider_credential_entity.dart';
import 'flutterfire_failure_format.dart';
import 'flutterfire_provider_format.dart';
import 'flutterfire_user_format.dart';

class FlutterFireAuthDatasource {
  const FlutterFireAuthDatasource(
    this.auth, {
    required this.isWeb,
    this.languageCode,
    this.userFormat = const FlutterFireUserFormat(),
    this.failureFormat = const FlutterFireFailureFormat(),
    this.providerFormat = const FlutterFireProviderFormat(),
  });

  final FirebaseAuth auth;
  final bool isWeb;
  final String Function()? languageCode;
  final FlutterFireUserFormat userFormat;
  final FlutterFireFailureFormat failureFormat;
  final FlutterFireProviderFormat providerFormat;

  Stream<AuthUserEntity?> watchUser() =>
      auth.userChanges().map(userFormat.toEntityOrNull);

  AuthUserEntity? currentUser() => userFormat.toEntityOrNull(auth.currentUser);

  /// On reload, `user-not-found` means the account was deleted, while on
  /// sign-in it means a wrong email.
  Future<AuthUserEntity?> reloadUser() async {
    final user = auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      await user.reload();
      await auth.currentUser?.getIdToken(true);
    } on FirebaseAuthException catch (exception, stackTrace) {
      final failure = failureFormat.toAuthFailure(exception, stackTrace);
      final isAccountGone =
          exception.code == 'user-not-found' || failure.endsSession;

      if (isAccountGone == false) {
        throw failure;
      }

      await auth.signOut();

      return null;
    }

    return currentUser();
  }

  Future<String?> idToken() {
    return _translateFailures(() async => auth.currentUser?.getIdToken());
  }

  Future<void> signOut() => _translateFailures(auth.signOut);

  Future<AuthUserEntity> signIn(String email, String password) {
    return _signInWith(
      () => auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  Future<AuthUserEntity> signUp(String email, String password) {
    return _signInWith(
      () => auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  Future<AuthUserEntity> signInAsGuest() => _signInWith(auth.signInAnonymously);

  Future<AuthUserEntity> linkEmailPassword(String email, String password) {
    return _signInWith(
      () => _requireUser().linkWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      ),
    );
  }

  Future<AuthUserEntity> signInWithCustomToken(String customToken) {
    return _signInWith(() => auth.signInWithCustomToken(customToken));
  }

  Future<AuthUserEntity> signInWithCredential(AuthCredential credential) {
    return _signInWith(() => auth.signInWithCredential(credential));
  }

  Future<AuthUserEntity> signInWithProviderCredential(
    AuthProviderEnum provider,
    ProviderCredentialEntity credential,
  ) {
    return signInWithCredential(
      providerFormat.toCredential(provider, credential),
    );
  }

  Future<AuthUserEntity> signInWithFirebaseFlow(AuthProviderEnum provider) {
    final firebaseProvider = providerFormat.toProvider(provider);

    return _signInWith(
      () => isWeb
          ? auth.signInWithPopup(firebaseProvider)
          : auth.signInWithProvider(firebaseProvider),
    );
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _translateFailures(() async {
      await _applyLanguageCode();
      await auth.sendPasswordResetEmail(email: email);
    });
  }

  Future<void> confirmPasswordReset(String code, String newPassword) {
    return _translateFailures(
      () => auth.confirmPasswordReset(code: code, newPassword: newPassword),
    );
  }

  Future<void> sendVerificationEmail() {
    return _translateFailures(() async {
      await _applyLanguageCode();
      await _requireUser().sendEmailVerification();
    });
  }

  Future<void> deleteAccount() {
    return _translateFailures(() => _requireUser().delete());
  }

  /// `userChanges` sends the changed user, as `watchUser` promises.
  Future<AuthUserEntity> changeDisplayName(String displayName) {
    return _translateFailures(() async {
      final user = _requireUser();

      await user.updateDisplayName(displayName);
      await user.reload();

      return userFormat.toEntity(auth.currentUser ?? user);
    });
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _translateFailures(() async {
      final user = _requireUser();
      final currentCredential = EmailAuthProvider.credential(
        email: user.email ?? '',
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(currentCredential);
      await user.updatePassword(newPassword);
    });
  }

  Future<void> confirmEmail(String code) {
    return _translateFailures(() => auth.applyActionCode(code));
  }

  Future<void> applyLanguageCode() => _applyLanguageCode();

  Future<void> _applyLanguageCode() async {
    final code = languageCode?.call() ?? '';

    if (code.isNotEmpty) {
      await auth.setLanguageCode(code);
    }
  }

  User _requireUser() {
    final user = auth.currentUser;

    if (user == null) {
      throw AuthFailure(
        AuthFailureReasonEnum.sessionExpired,
        StackTrace.current,
      );
    }

    return user;
  }

  Future<AuthUserEntity> _signInWith(
    Future<UserCredential> Function() signIn,
  ) async {
    final credential = await _translateFailures(signIn);
    final user = credential.user ?? _requireUser();

    return userFormat.toEntity(user);
  }

  Future<T> _translateFailures<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseAuthException catch (exception, stackTrace) {
      throw failureFormat.toAuthFailure(exception, stackTrace);
    }
  }
}
