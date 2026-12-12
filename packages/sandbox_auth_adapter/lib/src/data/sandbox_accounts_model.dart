import 'dart:convert';

import 'package:feature_auth/feature_auth.dart';

import '../domain/entities/sandbox_account_entity.dart';

class SandboxAccountsModel {
  const SandboxAccountsModel(this.accounts);

  final List<SandboxAccountEntity> accounts;

  static SandboxAccountsModel? tryParse(String source) {
    final Object? json;

    try {
      json = jsonDecode(source);
    } on FormatException {
      return null;
    }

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
