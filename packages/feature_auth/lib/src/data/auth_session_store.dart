import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/auth_session_repository.dart';
import '../domain/contracts/auth_session_datasource.dart';
import '../domain/contracts/auth_tokens_datasource.dart';
import '../domain/entities/auth_failure.dart';
import '../domain/entities/auth_failure_reason_enum.dart';
import '../domain/entities/auth_tokens_entity.dart';
import '../domain/entities/auth_user_entity.dart';
import 'auth_tokens_model.dart';

class AuthSessionStore implements AuthSessionRepository {
  AuthSessionStore(
    this.sessionDatasource,
    this.tokensDatasource, {
    this.clock = DateTime.now,
    this.refreshMargin = const Duration(minutes: 5),
  });

  final AuthSessionDatasource sessionDatasource;
  final AuthTokensDatasource tokensDatasource;
  final DateTime Function() clock;
  final Duration refreshMargin;

  final _userChanges = StreamController<AuthUserEntity?>.broadcast();

  Future<AuthTokensEntity?>? _ongoingRefresh;

  Future<AuthUserEntity> save(AuthTokensEntity tokens) async {
    await sessionDatasource.write(AuthTokensModel(tokens).toJson());
    _userChanges.add(tokens.user);

    return tokens.user;
  }

  Future<AuthTokensEntity?> validTokens() async {
    final tokens = await _readTokens();

    if (tokens == null) {
      return null;
    }

    final refreshAt = tokens.expiresAt.subtract(refreshMargin);

    return clock().isBefore(refreshAt) ? tokens : _refreshOnce(tokens);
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

      final storedResult = await currentUser();
      final shouldSkipStoredUser = hasNewerUser || listener.isClosed;

      if (shouldSkipStoredUser) {
        return;
      }

      if (storedResult.isFailure) {
        listener.addError(
          storedResult.failure,
          storedResult.failure.stackTrace,
        );
        return;
      }

      listener.add(storedResult.success);
    });
  }

  @override
  Future<Result<AuthUserEntity?>> currentUser() async {
    try {
      return Result.success((await _readTokens())?.user);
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
      final tokens = await _readTokens();

      await _clearTokens();

      if (tokens != null) {
        await tokensDatasource.revoke(tokens);
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// The refresh comes first so the claims inside the access token (such as
  /// email_verified) match the reloaded user.
  Future<AuthUserEntity?> _reloadUser() async {
    final stored = await _readTokens();

    if (stored == null) {
      return null;
    }

    final tokens = await _refreshOnce(stored);

    if (tokens == null) {
      return null;
    }

    try {
      final user = await tokensDatasource.fetchUser(tokens);
      final isStillStored = await _isStillStored(tokens);

      if (isStillStored == false) {
        return (await _readTokens())?.user;
      }

      return await save(tokens.withUser(user));
    } on AuthFailure catch (failure) {
      await _endSessionOrRethrow(failure, tokens);

      return null;
    }
  }

  Future<AuthTokensEntity?> _refreshOnce(AuthTokensEntity tokens) {
    return _ongoingRefresh ??= _refreshAndStore(
      tokens,
    ).whenComplete(() => _ongoingRefresh = null);
  }

  Future<AuthTokensEntity?> _refreshAndStore(AuthTokensEntity tokens) async {
    try {
      final refreshed = await tokensDatasource.refresh(tokens);
      final isStillStored = await _isStillStored(tokens);

      if (isStillStored == false) {
        return await _readTokens();
      }

      await sessionDatasource.write(AuthTokensModel(refreshed).toJson());

      return refreshed;
    } on AuthFailure catch (failure) {
      await _endSessionOrRethrow(failure, tokens);

      return null;
    }
  }

  /// Guards against a sign-out (or another sign-in) that happened while a
  /// request was in flight: its answer must not bring the old session back.
  Future<bool> _isStillStored(AuthTokensEntity tokens) async {
    final stored = await _readTokens();

    return stored?.refreshToken == tokens.refreshToken;
  }

  Future<void> _endSessionOrRethrow(
    AuthFailure failure,
    AuthTokensEntity tokens,
  ) async {
    if (failure.endsSession == false) {
      failure.throwError();
    }

    if (await _isStillStored(tokens)) {
      await _clearTokens();
    }
  }

  Future<AuthTokensEntity?> _readTokens() async {
    final source = await sessionDatasource.read();

    return source == null ? null : AuthTokensModel.tryParse(source)?.entity;
  }

  /// After the account was deleted: there is nothing left to revoke.
  Future<void> forgetTokens() => _clearTokens();

  Future<void> _clearTokens() async {
    await sessionDatasource.delete();
    _userChanges.add(null);
  }
}
