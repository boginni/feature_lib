@Tags(['emulator'])
library;

import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:flutter_test/flutter_test.dart';

const _emulatorHost = '127.0.0.1:9099';
const _projectId = 'demo-feature-auth';

class _FakeRecaptcha implements PhoneVerificationTokenDatasource {
  @override
  Future<String> requestRecaptchaToken(String phoneNumber) async => 'ignored';
}

class _FakeGoogle implements ProviderCredentialDatasource {
  @override
  Future<ProviderCredentialEntity> requestCredential() async {
    return const ProviderCredentialEntity(
      idToken:
          '{"sub":"google-1","email":"ana@gmail.com","email_verified":true}',
    );
  }
}

void main() {
  final dio = Dio();
  late InMemoryAuthSessionDatasource storage;
  late AuthAdapter adapter;

  AuthAdapter createAdapter() => createFirebaseAuthAdapter(
    dio,
    storage,
    settings: const FirebaseAuthSettingsEntity(
      apiKey: 'fake-key',
      emulatorHost: _emulatorHost,
    ),
    credentialDatasources: {AuthProviderEnum.google: _FakeGoogle()},
    phoneVerificationTokenDatasource: _FakeRecaptcha(),
  );

  Future<List<dynamic>> emulatorList(String path, String key) async {
    final response = await dio.get<Map<String, dynamic>>(
      'http://$_emulatorHost/emulator/v1/projects/$_projectId/$path',
    );

    return response.data![key] as List<dynamic>;
  }

  Future<String> lastEmailedCode() async =>
      (await emulatorList('oobCodes', 'oobCodes')).last['oobCode'] as String;

  AuthFailureReasonEnum reasonOf(dynamic failure) =>
      (failure as AuthFailure).reason;

  setUp(() async {
    await dio.delete<void>(
      'http://$_emulatorHost/emulator/v1/projects/$_projectId/accounts',
    );
    storage = InMemoryAuthSessionDatasource();
    adapter = createAdapter();
  });

  test('given a new email when signing up, out and in '
      'then the same user comes back and tokens are issued', () async {
    final created = await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    expect(created.success.isEmailVerified, isFalse);
    expect(created.success.isGuest, isFalse);

    await adapter.session.signOut();
    expect((await adapter.session.currentUser()).success, isNull);
    expect((await adapter.session.accessToken()).success, isNull);

    final again = await adapter.emailPassword!.signIn('a@b.co', 'secret1');
    expect(again.success, created.success);
    expect((await adapter.session.accessToken()).success, isNotEmpty);
  });

  test('given wrong input when authenticating '
      'then each failure has its own reason', () async {
    final emailPassword = adapter.emailPassword!;
    await emailPassword.signUp('a@b.co', 'secret1');

    final wrongPassword = await emailPassword.signIn('a@b.co', 'nope123');
    final unknownEmail = await emailPassword.signIn('x@b.co', 'nope123');
    final repeatedEmail = await emailPassword.signUp('a@b.co', 'secret1');
    final weakPassword = await emailPassword.signUp('c@b.co', '123');

    expect(
      [
        wrongPassword,
        unknownEmail,
        repeatedEmail,
        weakPassword,
      ].map((result) => reasonOf(result.failure)),
      [
        AuthFailureReasonEnum.invalidCredentials,
        AuthFailureReasonEnum.invalidCredentials,
        AuthFailureReasonEnum.emailAlreadyInUse,
        AuthFailureReasonEnum.weakPassword,
      ],
    );
  });

  test('given a guest when upgrading '
      'then keeps the id and stops being a guest', () async {
    final guest = await adapter.guest!.continueAsGuest();
    expect(guest.success.isGuest, isTrue);
    expect((await adapter.session.reloadUser()).success!.isGuest, isTrue);

    final upgraded = await adapter.guest!.upgradeGuest('g@b.co', 'secret1');
    expect(upgraded.success.id, guest.success.id);
    expect(upgraded.success.isGuest, isFalse);

    final again = await adapter.emailPassword!.signIn('g@b.co', 'secret1');
    expect(again.success.id, guest.success.id);
  });

  test('given an unverified email when the emailed code is confirmed '
      'then the reloaded user is verified', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    final sent = await adapter.emailVerification!.sendVerificationEmail();
    expect(sent.isSuccess, isTrue);

    final code = await lastEmailedCode();
    final confirmed = await adapter.emailVerification!.confirmEmail(code);
    expect(confirmed.isSuccess, isTrue);

    final reloaded = await adapter.session.reloadUser();
    expect(reloaded.success!.isEmailVerified, isTrue);

    final repeated = await adapter.emailVerification!.confirmEmail(code);
    expect(reasonOf(repeated.failure), AuthFailureReasonEnum.expiredCode);
  });

  test('given a forgotten password when resetting it with the emailed code '
      'then only the new password signs in', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    final recovery = adapter.passwordRecovery!;

    expect((await recovery.sendPasswordResetEmail('a@b.co')).isSuccess, isTrue);
    final code = await lastEmailedCode();
    final reset = await recovery.confirmPasswordReset(code, 'secret2');
    expect(reset.isSuccess, isTrue);

    final old = await adapter.emailPassword!.signIn('a@b.co', 'secret1');
    final current = await adapter.emailPassword!.signIn('a@b.co', 'secret2');
    expect(old.isFailure, isTrue);
    expect(current.isSuccess, isTrue);

    final unknown = await recovery.sendPasswordResetEmail('nobody@b.co');
    expect(unknown.isSuccess, isTrue);
  });

  test('given a phone number when verifying the texted code '
      'then signs in, and a wrong code does not', () async {
    final oneTimeCode = adapter.oneTimeCode!;
    final challenge = await oneTimeCode.requestCode('+5527999990000');
    final codes = await emulatorList('verificationCodes', 'verificationCodes');

    final wrong = await oneTimeCode.verifyCode(challenge.success.id, '000000');
    expect(reasonOf(wrong.failure), AuthFailureReasonEnum.invalidCode);

    final user = await oneTimeCode.verifyCode(
      challenge.success.id,
      codes.last['code'] as String,
    );
    expect(user.success.phoneNumber, '+5527999990000');
    expect(user.success.isGuest, isFalse);
  });

  test('given a Google credential when signing in '
      'then the user is verified', () async {
    final result = await adapter.provider!.signInWithProvider(
      AuthProviderEnum.google,
    );

    expect(result.success.email, 'ana@gmail.com');
    expect(result.success.isEmailVerified, isTrue);
  });

  test('given a signed-in user when deleting the account '
      'then the session ends and the account is gone', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    final deletion = await adapter.accountDeletion!.deleteAccount();

    expect(deletion.isSuccess, isTrue);
    expect((await adapter.session.currentUser()).success, isNull);
    expect(await storage.read(), isNull);
    final signIn = await adapter.emailPassword!.signIn('a@b.co', 'secret1');
    expect(
      (signIn.failure as AuthFailure).reason,
      AuthFailureReasonEnum.invalidCredentials,
    );
  });

  test('given a deleted account when reloading '
      'then the session ends', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    await dio.delete<void>(
      'http://$_emulatorHost/emulator/v1/projects/$_projectId/accounts',
    );

    final reloaded = await adapter.session.reloadUser();

    expect(reloaded.isSuccess, isTrue);
    expect(reloaded.success, isNull);
    expect(await storage.read(), isNull);
  });

  test('given a stored session when the app starts again '
      'then the user is still signed in', () async {
    final user = await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    final restarted = createAdapter();

    expect((await restarted.session.currentUser()).success, user.success);
    expect((await restarted.session.reloadUser()).success, user.success);
  });
}
