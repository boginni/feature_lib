import 'dart:async';

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTokensSource implements AuthTokensDatasource {
  int refreshCount = 0;
  Completer<void>? refreshGate;
  AuthFailureReasonEnum? failureReason;
  AuthUserEntity fetchedUser = const AuthUserEntity(id: 'ana');

  @override
  Future<AuthTokensEntity> refresh(AuthTokensEntity tokens) async {
    refreshCount++;
    await refreshGate?.future;
    final reason = failureReason;

    if (reason != null) {
      throw AuthFailure(reason, StackTrace.current);
    }

    return AuthTokensEntity(
      user: tokens.user,
      accessToken: 'access-refreshed',
      refreshToken: 'refresh-rotated',
      expiresAt: DateTime.utc(2030),
    );
  }

  @override
  Future<AuthUserEntity> fetchUser(AuthTokensEntity tokens) async =>
      fetchedUser;

  @override
  Future<void> revoke(AuthTokensEntity tokens) async {}
}

AuthTokensEntity _tokens({
  String userId = 'ana',
  String refreshToken = 'refresh',
  required DateTime expiresAt,
}) => AuthTokensEntity(
  user: AuthUserEntity(id: userId),
  accessToken: 'access-$userId',
  refreshToken: refreshToken,
  expiresAt: expiresAt,
);

void main() {
  final now = DateTime.utc(2026);
  final expired = _tokens(expiresAt: now);
  late _FakeTokensSource source;
  late InMemoryAuthSessionDatasource storage;
  late AuthSessionStore session;

  setUp(() {
    source = _FakeTokensSource();
    storage = InMemoryAuthSessionDatasource();
    session = AuthSessionStore(storage, source, clock: () => now);
  });

  test(
    'given a fresh token when asking for it then does not refresh',
    () async {
      await session.save(_tokens(expiresAt: now.add(const Duration(hours: 1))));

      expect((await session.accessToken()).success, 'access-ana');
      expect(source.refreshCount, 0);
    },
  );

  test('given an expired token when asked for twice at once '
      'then refreshes once', () async {
    await session.save(expired);

    final results = await Future.wait([
      session.accessToken(),
      session.accessToken(),
    ]);

    expect(results.map((result) => result.success), [
      'access-refreshed',
      'access-refreshed',
    ]);
    expect(source.refreshCount, 1);
  });

  test('given a refresh in flight when signing out '
      'then the session does not come back', () async {
    await session.save(expired);
    source.refreshGate = Completer();

    final pendingToken = session.accessToken();
    await pumpEventQueue();
    await session.signOut();
    source.refreshGate!.complete();

    expect((await pendingToken).success, isNull);
    expect((await session.currentUser()).success, isNull);
  });

  test('given a refresh in flight when another user signs in '
      'then the new user stays', () async {
    await session.save(expired);
    source.refreshGate = Completer();

    final pendingToken = session.accessToken();
    await pumpEventQueue();
    await session.save(
      _tokens(
        userId: 'bia',
        refreshToken: 'refresh-bia',
        expiresAt: now.add(const Duration(hours: 1)),
      ),
    );
    source.refreshGate!.complete();

    expect((await pendingToken).success, 'access-bia');
    expect((await session.currentUser()).success!.id, 'bia');
  });

  test('given no connection when refreshing '
      'then fails but keeps the user signed in', () async {
    await session.save(expired);
    source.failureReason = AuthFailureReasonEnum.serverUnavailable;

    expect((await session.accessToken()).isFailure, isTrue);
    expect((await session.currentUser()).success!.id, 'ana');
  });

  test('given a revoked session when refreshing '
      'then watchers see the user leave', () async {
    await session.save(expired);
    source.failureReason = AuthFailureReasonEnum.sessionExpired;
    final users = <String?>[];
    final subscription = session.watchUser().listen(
      (user) => users.add(user?.id),
    );
    await pumpEventQueue();

    expect((await session.accessToken()).success, isNull);
    await pumpEventQueue();

    expect(users, ['ana', null]);
    await subscription.cancel();
  });

  test('given a verified email when reloading '
      'then stores the new user with a new token', () async {
    await session.save(expired);
    source.fetchedUser = const AuthUserEntity(id: 'ana', isEmailVerified: true);

    expect((await session.reloadUser()).success!.isEmailVerified, isTrue);
    expect((await session.currentUser()).success!.isEmailVerified, isTrue);
    expect((await session.accessToken()).success, 'access-refreshed');
  });

  test('given unreadable stored data when starting '
      'then counts as signed out', () async {
    await storage.write('{not json');

    expect((await session.currentUser()).success, isNull);
  });
}
