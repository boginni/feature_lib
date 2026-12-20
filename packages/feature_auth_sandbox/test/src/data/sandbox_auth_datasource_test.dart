import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';

void main() {
  late InMemoryAuthSessionDatasource sessionStorage;
  late InMemoryAuthSessionDatasource accountsStorage;
  late List<SandboxMessageEntity> messages;
  late SandboxAuthDatasource datasource;
  late AuthAdapter adapter;

  void startApp({
    OneTimeCodeChannelEnum channel = OneTimeCodeChannelEnum.email,
    List<SandboxAccountEntity> initialAccounts = const [],
  }) {
    messages = [];
    datasource = SandboxAuthDatasource(
      SandboxAccountsDatasource(
        accountsStorage,
        initialAccounts: initialAccounts,
      ),
      onMessageSent: messages.add,
      channel: channel,
      store: SandboxAuthStore(),
    );
    adapter = createSandboxAuthAdapter(sessionStorage, datasource);
  }

  AuthFailureReasonEnum reasonOf(dynamic failure) =>
      (failure as AuthFailure).reason;

  setUp(() {
    sessionStorage = InMemoryAuthSessionDatasource();
    accountsStorage = InMemoryAuthSessionDatasource();
    startApp();
  });

  test('given an account when the app restarts '
      'then the user is signed in and the password still works', () async {
    final created = await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    startApp();

    expect((await adapter.session.reloadUser()).success, created.success);
    final again = await adapter.emailPassword!.signIn('A@b.co', 'secret1');
    expect(again.success, created.success);
  });

  test('given initial accounts when another one is created '
      'then both can sign in', () async {
    startApp(
      initialAccounts: const [
        SandboxAccountEntity(
          user: AuthUserEntity(id: 'ana', email: 'ana@b.co'),
          password: 'secret1',
        ),
      ],
    );
    await adapter.emailPassword!.signUp('bia@b.co', 'secret2');

    final ana = await adapter.emailPassword!.signIn('ana@b.co', 'secret1');
    final bia = await adapter.emailPassword!.signIn('bia@b.co', 'secret2');

    expect(ana.success.id, 'ana');
    expect(bia.isSuccess, isTrue);
  });

  test('given two accounts when one is deleted '
      'then only that one is gone and its session ends', () async {
    await adapter.emailPassword!.signUp('bia@example.com', 'secret1');
    await adapter.emailPassword!.signUp('ana@example.com', 'secret1');

    final deletion = await adapter.accountDeletion!.deleteAccount();

    expect(deletion.isSuccess, isTrue);
    expect((await adapter.session.currentUser()).success, isNull);
    final deletedSignIn = await adapter.emailPassword!.signIn(
      'ana@example.com',
      'secret1',
    );
    final keptSignIn = await adapter.emailPassword!.signIn(
      'bia@example.com',
      'secret1',
    );
    expect(deletedSignIn.isFailure, isTrue);
    expect(keptSignIn.isSuccess, isTrue);
  });

  test('given a verification email when its code is used twice '
      'then only the first one counts', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    await adapter.emailVerification!.sendVerificationEmail();
    final message = messages.single;
    expect(message.kind, SandboxMessageKindEnum.emailVerification);
    expect(message.destination, 'a@b.co');

    final first = await adapter.emailVerification!.confirmEmail(message.code);
    final second = await adapter.emailVerification!.confirmEmail(message.code);

    expect(first.isSuccess, isTrue);
    expect(reasonOf(second.failure), AuthFailureReasonEnum.expiredCode);
    final user = (await adapter.session.reloadUser()).success!;
    expect(user.isEmailVerified, isTrue);
  });

  test('given two accounts recovering passwords when one link is used '
      'then changes only that account', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    await adapter.emailPassword!.signUp('c@b.co', 'secret1');
    final recovery = adapter.passwordRecovery!;
    await recovery.sendPasswordResetEmail('a@b.co');
    await recovery.sendPasswordResetEmail('c@b.co');

    await recovery.confirmPasswordReset(messages.first.code, 'changed');

    final changed = await adapter.emailPassword!.signIn('a@b.co', 'changed');
    final other = await adapter.emailPassword!.signIn('c@b.co', 'secret1');
    expect(changed.isSuccess, isTrue);
    expect(other.isSuccess, isTrue);
  });

  test('given an unknown email when recovering the password '
      'then succeeds and sends nothing', () async {
    final result = await adapter.passwordRecovery!.sendPasswordResetEmail(
      'nobody@b.co',
    );

    expect(result.isSuccess, isTrue);
    expect(messages, isEmpty);
  });

  test('given the phone channel when the code is used again later '
      'then the same user comes back', () async {
    startApp(channel: OneTimeCodeChannelEnum.phone);
    final oneTimeCode = adapter.oneTimeCode!;

    Future<AuthUserEntity> signIn() async {
      final challenge = await oneTimeCode.requestCode('+5527999990000');
      final result = await oneTimeCode.verifyCode(
        challenge.success.id,
        messages.last.code,
      );

      return result.success;
    }

    final first = await signIn();
    final second = await signIn();

    expect(first.phoneNumber, '+5527999990000');
    expect(second, first);
  });

  test('given a failure on demand when signing in twice '
      'then only the first one fails', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');
    datasource.failNextRequest(AuthFailureReasonEnum.serverUnavailable);

    final first = await adapter.emailPassword!.signIn('a@b.co', 'secret1');
    final second = await adapter.emailPassword!.signIn('a@b.co', 'secret1');

    expect(reasonOf(first.failure), AuthFailureReasonEnum.serverUnavailable);
    expect(second.isSuccess, isTrue);
  });

  test('given verifiesEmailOnSignUp '
      'when an account is created '
      'then its email is already verified and no email is sent', () async {
    datasource = SandboxAuthDatasource(
      SandboxAccountsDatasource(accountsStorage),
      onMessageSent: messages.add,
      verifiesEmailOnSignUp: true,
      store: SandboxAuthStore(),
    );
    adapter = createSandboxAuthAdapter(sessionStorage, datasource);

    final created = await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    expect(created.success.isEmailVerified, isTrue);
    expect(messages, isEmpty);
  });

  test('given the default settings '
      'when an account is created '
      'then its email still needs verifying', () async {
    final created = await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    expect(created.success.isEmailVerified, isFalse);
  });

  test('given a changed name when the app restarts '
      'then the user still has it', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    final changed = await adapter.profile!.changeDisplayName('Ana');

    startApp();

    expect(changed.success.displayName, 'Ana');
    expect((await adapter.session.reloadUser()).success?.displayName, 'Ana');
  });

  test('given a changed password when signing in again '
      'then only the new one works', () async {
    await adapter.emailPassword!.signUp('a@b.co', 'secret1');

    final wrongCurrent = await adapter.passwordChange!.changePassword(
      currentPassword: 'nope',
      newPassword: 'secret2',
    );
    final change = await adapter.passwordChange!.changePassword(
      currentPassword: 'secret1',
      newPassword: 'secret2',
    );

    startApp();

    expect(
      reasonOf(wrongCurrent.failure),
      AuthFailureReasonEnum.invalidCredentials,
    );
    expect(change.isSuccess, isTrue);
    expect(
      (await adapter.emailPassword!.signIn('a@b.co', 'secret1')).isFailure,
      isTrue,
    );
    expect(
      (await adapter.emailPassword!.signIn('a@b.co', 'secret2')).isSuccess,
      isTrue,
    );
  });
}
