import 'package:feature_auth_custom/feature_auth_custom.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/entities/sandbox_account_entity.dart';
import '../domain/entities/sandbox_message_entity.dart';
import '../domain/entities/sandbox_message_kind_enum.dart';
import 'sandbox_accounts_datasource.dart';
import 'sandbox_auth_store.dart';

class SandboxAuthDatasource
    implements
        AuthTokensDatasource,
        CustomEmailPasswordDatasource,
        CustomGuestDatasource,
        CustomPasswordRecoveryDatasource,
        CustomEmailVerificationDatasource,
        CustomOneTimeCodeDatasource,
        CustomProviderDatasource,
        CustomAccountDeletionDatasource,
        CustomProfileDatasource,
        CustomPasswordChangeDatasource {
  const SandboxAuthDatasource(
    this.accounts, {
    required this.store,
    this.onMessageSent,
    this.verifiesEmailOnSignUp = false,
    this.oneTimeCode = '123456',
    this.channel = OneTimeCodeChannelEnum.email,
    this.providers = AuthProviderEnum.values,
    this.responseDelay = Duration.zero,
    this.sessionLifetime = const Duration(hours: 1),
    this.clock = DateTime.now,
  });

  final SandboxAccountsDatasource accounts;
  final SandboxAuthStore store;
  final void Function(SandboxMessageEntity message)? onMessageSent;

  /// For apps that show no emails: a new account starts with its email
  /// verified, as no one could open the link.
  final bool verifiesEmailOnSignUp;
  final String oneTimeCode;

  @override
  final OneTimeCodeChannelEnum channel;

  @override
  final List<AuthProviderEnum> providers;

  final Duration responseDelay;
  final Duration sessionLifetime;
  final DateTime Function() clock;

  void failNextRequest(AuthFailureReasonEnum reason) {
    store.nextFailureReason = reason;
  }

  @override
  Future<AuthTokensEntity> signIn(String email, String password) async {
    await _simulateResponse();
    final account = await accounts.withEmail(email);
    final isPasswordWrong =
        account == null ||
        account.password.isEmpty ||
        account.password != password;

    if (isPasswordWrong) {
      throw _createFailure(AuthFailureReasonEnum.invalidCredentials);
    }

    return _tokensFor(account.user);
  }

  @override
  Future<AuthTokensEntity> signUp(String email, String password) async {
    await _simulateResponse();
    await _requireUnusedEmail(email);

    return _saveAndSignIn(
      _newAccountUser(id: _newId(), email: email),
      password: password,
    );
  }

  @override
  Future<AuthTokensEntity> createGuest() async {
    await _simulateResponse();

    return _saveAndSignIn(AuthUserEntity(id: _newId(), isGuest: true));
  }

  @override
  Future<AuthTokensEntity> upgradeGuest(
    AuthTokensEntity guestTokens,
    String email,
    String password,
  ) async {
    await _simulateResponse();
    await _requireUnusedEmail(email);

    return _saveAndSignIn(
      _newAccountUser(id: guestTokens.user.id, email: email),
      password: password,
    );
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _simulateResponse();
    final account = await accounts.withEmail(email);

    if (account == null) {
      return;
    }

    final code = _newId();

    store.userIdsByResetCode[code] = account.user.id;
    _sendMessage(SandboxMessageKindEnum.passwordReset, email, code);
  }

  @override
  Future<void> confirmPasswordReset(String code, String newPassword) async {
    await _simulateResponse();
    final account = await _requireAccountForCode(
      store.userIdsByResetCode,
      code,
    );

    await accounts.save(
      SandboxAccountEntity(user: account.user, password: newPassword),
    );
  }

  @override
  Future<void> sendVerificationEmail(AuthTokensEntity tokens) async {
    await _simulateResponse();
    final code = _newId();

    store.userIdsByVerificationCode[code] = tokens.user.id;
    _sendMessage(
      SandboxMessageKindEnum.emailVerification,
      tokens.user.email,
      code,
    );
  }

  @override
  Future<void> confirmEmail(String code) async {
    await _simulateResponse();
    final account = await _requireAccountForCode(
      store.userIdsByVerificationCode,
      code,
    );

    await accounts.save(
      SandboxAccountEntity(
        user: _withVerifiedEmail(account.user),
        password: account.password,
      ),
    );
  }

  @override
  Future<String> requestChallengeId(String destination) async {
    await _simulateResponse();
    final challengeId = _newId();

    store.destinationsByChallengeId[challengeId] = destination;
    _sendMessage(SandboxMessageKindEnum.oneTimeCode, destination, oneTimeCode);

    return challengeId;
  }

  @override
  Future<AuthTokensEntity> verifyCode(String challengeId, String code) async {
    await _simulateResponse();

    if (code != oneTimeCode) {
      throw _createFailure(AuthFailureReasonEnum.invalidCode);
    }

    final destination = store.destinationsByChallengeId.remove(challengeId);

    if (destination == null) {
      throw _createFailure(AuthFailureReasonEnum.expiredCode);
    }

    return switch (channel) {
      OneTimeCodeChannelEnum.email => _signInWithVerifiedEmail(destination),
      OneTimeCodeChannelEnum.phone => _signInWithPhoneNumber(destination),
    };
  }

  @override
  Future<AuthTokensEntity> signInWithProvider(AuthProviderEnum provider) async {
    await _simulateResponse();

    return _signInWithVerifiedEmail('${provider.name}@example.com');
  }

  @override
  Future<AuthTokensEntity> refresh(AuthTokensEntity tokens) async {
    await _simulateResponse();

    return _tokensFor(await _requireSignedInUser(tokens));
  }

  @override
  Future<AuthUserEntity> fetchUser(AuthTokensEntity tokens) async {
    await _simulateResponse();

    return _requireSignedInUser(tokens);
  }

  @override
  Future<void> revoke(AuthTokensEntity tokens) => _simulateResponse();

  @override
  Future<void> deleteAccount(AuthTokensEntity tokens) async {
    await _simulateResponse();
    final user = await _requireSignedInUser(tokens);

    await accounts.delete(user.id);
  }

  @override
  Future<AuthTokensEntity> changeDisplayName(
    AuthTokensEntity tokens,
    String displayName,
  ) async {
    await _simulateResponse();
    final account = await _requireSignedInAccount(tokens);
    final user = account.user;
    final changedUser = AuthUserEntity(
      id: user.id,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: displayName,
      photoUrl: user.photoUrl,
      isEmailVerified: user.isEmailVerified,
      isGuest: user.isGuest,
    );

    await accounts.save(
      SandboxAccountEntity(user: changedUser, password: account.password),
    );

    return _tokensFor(changedUser);
  }

  @override
  Future<AuthTokensEntity> changePassword(
    AuthTokensEntity tokens, {
    required String currentPassword,
    required String newPassword,
  }) async {
    await _simulateResponse();
    final account = await _requireSignedInAccount(tokens);
    final isCurrentPasswordCorrect =
        account.password.isNotEmpty && account.password == currentPassword;

    if (isCurrentPasswordCorrect == false) {
      throw _createFailure(AuthFailureReasonEnum.invalidCredentials);
    }

    await accounts.save(
      SandboxAccountEntity(user: account.user, password: newPassword),
    );

    return _tokensFor(account.user);
  }

  /// Even a zero delay needs a timer, which never fires in a widget test that
  /// awaits the datasource without pumping.
  Future<void> _simulateResponse() async {
    if (responseDelay > Duration.zero) {
      await Future<void>.delayed(responseDelay);
    }

    final reason = store.nextFailureReason;

    store.nextFailureReason = null;

    if (reason != null) {
      throw _createFailure(reason);
    }
  }

  void _sendMessage(
    SandboxMessageKindEnum kind,
    String destination,
    String code,
  ) {
    onMessageSent?.call(
      SandboxMessageEntity(kind: kind, destination: destination, code: code),
    );
  }

  Future<AuthTokensEntity> _signInWithVerifiedEmail(String email) async {
    final account = await accounts.withEmail(email);
    final user = account?.user ?? AuthUserEntity(id: _newId(), email: email);

    return _saveAndSignIn(
      _withVerifiedEmail(user),
      password: account?.password ?? '',
    );
  }

  Future<AuthTokensEntity> _signInWithPhoneNumber(String phoneNumber) async {
    final account = await accounts.withPhoneNumber(phoneNumber);

    if (account != null) {
      return _tokensFor(account.user);
    }

    return _saveAndSignIn(
      AuthUserEntity(id: _newId(), phoneNumber: phoneNumber),
    );
  }

  AuthUserEntity _newAccountUser({required String id, required String email}) {
    return AuthUserEntity(
      id: id,
      email: email,
      isEmailVerified: verifiesEmailOnSignUp,
    );
  }

  AuthUserEntity _withVerifiedEmail(AuthUserEntity user) {
    return AuthUserEntity(
      id: user.id,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
      isEmailVerified: true,
    );
  }

  Future<AuthTokensEntity> _saveAndSignIn(
    AuthUserEntity user, {
    String password = '',
  }) async {
    await accounts.save(SandboxAccountEntity(user: user, password: password));

    return _tokensFor(user);
  }

  Future<void> _requireUnusedEmail(String email) async {
    if (await accounts.withEmail(email) != null) {
      throw _createFailure(AuthFailureReasonEnum.emailAlreadyInUse);
    }
  }

  Future<AuthUserEntity> _requireSignedInUser(AuthTokensEntity tokens) async {
    final account = await _requireSignedInAccount(tokens);

    return account.user;
  }

  Future<SandboxAccountEntity> _requireSignedInAccount(
    AuthTokensEntity tokens,
  ) async {
    final account = await accounts.withId(tokens.user.id);

    if (account == null) {
      throw _createFailure(AuthFailureReasonEnum.sessionExpired);
    }

    return account;
  }

  Future<SandboxAccountEntity> _requireAccountForCode(
    Map<String, String> userIdsByCode,
    String code,
  ) async {
    final userId = userIdsByCode.remove(code);
    final account = userId == null ? null : await accounts.withId(userId);

    if (account == null) {
      throw _createFailure(AuthFailureReasonEnum.expiredCode);
    }

    return account;
  }

  AuthTokensEntity _tokensFor(AuthUserEntity user) {
    return AuthTokensEntity(
      user: user,
      accessToken: _newId(),
      refreshToken: _newId(),
      expiresAt: clock().add(sessionLifetime),
    );
  }

  String _newId() => List.generate(
    4,
    (_) => store.random.nextInt(0x10000).toRadixString(16).padLeft(4, '0'),
  ).join();

  AuthFailure _createFailure(AuthFailureReasonEnum reason) =>
      AuthFailure(reason, StackTrace.current, detail: 'sandbox');
}
