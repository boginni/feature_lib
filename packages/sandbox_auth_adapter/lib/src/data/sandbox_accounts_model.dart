import 'dart:convert';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:feature_auth/feature_auth.dart';

import '../domain/entities/sandbox_account_entity.dart';

class SandboxAccountsModel {
  const SandboxAccountsModel(this.accounts);

  final List<SandboxAccountEntity> accounts;

  static SandboxAccountsModel? tryParse(String source) {
    final jsonResult = _decodeJson(source);
    final json = jsonResult.isFailure ? null : jsonResult.success;

    if (json is! List) {
      return null;
    }

    return SandboxAccountsModel([
      for (final account in json.whereType<Map<String, dynamic>>())
        SandboxAccountEntity(
          user: AuthUserEntity(
            id: '${account['id']}',
            email: '${account['email'] ?? ''}',
            phoneNumber: '${account['phoneNumber'] ?? ''}',
            displayName: '${account['displayName'] ?? ''}',
            photoUrl: '${account['photoUrl'] ?? ''}',
            isEmailVerified: account['isEmailVerified'] == true,
            isGuest: account['isGuest'] == true,
          ),
          password: '${account['password'] ?? ''}',
        ),
    ]);
  }

  static Result<Object?> _decodeJson(String source) {
    try {
      return Result.success(jsonDecode(source));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String toJson() {
    return jsonEncode([
      for (final account in accounts)
        {
          'id': account.user.id,
          'email': account.user.email,
          'phoneNumber': account.user.phoneNumber,
          'displayName': account.user.displayName,
          'photoUrl': account.user.photoUrl,
          'isEmailVerified': account.user.isEmailVerified,
          'isGuest': account.user.isGuest,
          'password': account.password,
        },
    ]);
  }
}
