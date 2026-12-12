import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/auth_session.dart';
import '../domain/contracts/auth_session_storage.dart';
import '../domain/contracts/auth_tokens_source.dart';
import '../domain/entities/auth_failure.dart';
import '../domain/entities/auth_failure_reason_enum.dart';
import '../domain/entities/auth_tokens_entity.dart';
import '../domain/entities/auth_user_entity.dart';
import 'auth_tokens_model.dart';

class StoredAuthSession implements AuthSession {
  StoredAuthSession(
    this.storage,
    this.tokensSource, {
    this.clock = DateTime.now,
    this.refreshMargin = const Duration(minutes: 5),
  });

  final AuthSessionStorage storage;
  final AuthTokensSource tokensSource;
  final DateTime Function() clock;
  final Duration refreshMargin;

  final _userChanges = StreamController<AuthUserEntity?>.broadcast();

  Future<AuthTokensEntity?>? _ongoingRefresh;

  Future<AuthUserEntity> save(AuthTokensEntity tokens) async {
    await storage.write(AuthTokensModel(tokens).toJson());
    _userChanges.add(tokens.user);

    return tokens.user;
  }

  Future<AuthTokensEntity?> validTokens() async {
    final tokens = await _read();

    if (tokens == null) {
      return null;
    }

    final refreshAt = tokens.expiresAt.subtract(refreshMargin);

    return clock().isBefore(refreshAt) ? tokens : _refresh(tokens);
  }

  Future<AuthTokensEntity> requireValidTokens() async {
    final tokens = await validTokens();

    if (tokens == null) {
      throw AuthFailure(
        AuthFailureReasonEnum.sessionExpired,
        StackTrace.current,
      );
    }

    return tokens;
  }

  @override
  Stream<AuthUserEntity?> watchUser() {
    return Stream.multi((listener) async {
      var hasNewerUser = false;

      final subscription = _userChanges.stream.listen((user) {
        hasNewerUser = true;
        listener.add(user);
      });
      listener.onCancel = subscription.cancel;

      final stored = await currentUser();
      final canSendStoredUser = !hasNewerUser && !listener.isClosed;

      if (!canSendStoredUser) {
        return;
      }

      if (stored.isFailure) {
        listener.addError(stored.failure, stored.failure.stackTrace);
        return;
      }

      listener.add(stored.success);
    });
  }

  @override
  Future<Result<AuthUserEntity?>> currentUser() async {
    try {
      return Result.success((await _read())?.user);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity?>> reloadUser() async {
    try {
      return Result.success(await _reloadUser());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> accessToken() async {
    try {
      return Result.success((await validTokens())?.accessToken);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      final tokens = await _read();
      await _clear();

      if (tokens != null) {
        await tokensSource.revoke(tokens);
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  // The refresh comes first so the claims inside the access token (such as
  // email_verified) match the reloaded user.
  Future<AuthUserEntity?> _reloadUser() async {
    final stored = await _read();

    if (stored == null) {
      return null;
    }

    final tokens = await _refresh(stored);

    if (tokens == null) {
      return null;
    }

    try {
      final user = await tokensSource.fetchUser(tokens);

      if (!await _isStillStored(tokens)) {
        return (await _read())?.user;
      }

      return await save(tokens.withUser(user));
    } on AuthFailure catch (failure) {
      await _endSessionOrRethrow(failure, tokens);

      return null;
    }
  }

  Future<AuthTokensEntity?> _refresh(AuthTokensEntity tokens) {
    return _ongoingRefresh ??= _refreshAndStore(
      tokens,
    ).whenComplete(() => _ongoingRefresh = null);
  }

  Future<AuthTokensEntity?> _refreshAndStore(AuthTokensEntity tokens) async {
    try {
      final refreshed = await tokensSource.refresh(tokens);

      if (!await _isStillStored(tokens)) {
        return await _read();
      }

      await storage.write(AuthTokensModel(refreshed).toJson());

      return refreshed;
    } on AuthFailure catch (failure) {
      await _endSessionOrRethrow(failure, tokens);

      return null;
    }
  }

  // Guards against a sign-out (or another sign-in) that happened while a
  // request was in flight: its answer must not bring the old session back.
  Future<bool> _isStillStored(AuthTokensEntity tokens) async {
    final stored = await _read();

    return stored?.refreshToken == tokens.refreshToken;
  }

  Future<void> _endSessionOrRethrow(
    AuthFailure failure,
    AuthTokensEntity tokens,
  ) async {
    if (!failure.endsSession) {
      failure.throwError();
    }

    if (await _isStillStored(tokens)) {
      await _clear();
    }
  }

  Future<AuthTokensEntity?> _read() async {
    final source = await storage.read();

    return source == null ? null : AuthTokensModel.tryParse(source)?.entity;
  }

  Future<void> _clear() async {
    await storage.delete();
    _userChanges.add(null);
  }
}
