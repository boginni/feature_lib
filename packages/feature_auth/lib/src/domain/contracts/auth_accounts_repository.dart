import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_accounts_entity.dart';
import '../entities/auth_user_entity.dart';

/// Several accounts on one device, one active at a time. Each account's id
/// names its own session (a storage key, a Firebase app), so the app creates
/// its `AuthAdapter` for the active one and starts again after a switch.
abstract interface class AuthAccountsRepository {
  /// Starts with one account, without a user, the first time.
  Future<Result<AuthAccountsEntity>> load();

  /// A new account without a user becomes active, for the next sign-in. Gives
  /// back the same accounts when the active one has no user yet.
  Future<Result<AuthAccountsEntity>> addAccount();

  Future<Result<AuthAccountsEntity>> switchTo(String accountId);

  /// Saves who signed in to [accountId], to list it later.
  Future<Result<AuthAccountsEntity>> remember(
    String accountId,
    AuthUserEntity user,
  );

  /// After signing out of it. Another account becomes active, or a new one
  /// without a user when it was the last.
  Future<Result<AuthAccountsEntity>> remove(String accountId);
}
