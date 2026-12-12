import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = AuthFieldsValidator();

  test('given emails when validating then accepts only complete ones', () {
    expect(validator.validateEmail('ana@example.com'), isEmpty);

    for (final email in ['', 'ana', 'ana@example', 'ana @example.com']) {
      expect(validator.validateEmail(email), {AuthFieldErrorEnum.invalidEmail});
    }
  });

  test('given a phone number with separators when normalized '
      'then is valid only with the country code', () {
    final complete = validator.normalizePhoneNumber('+55 (27) 99999-9999');
    final withoutCountry = validator.normalizePhoneNumber('(27) 99999-9999');

    expect(complete, '+5527999999999');
    expect(validator.validatePhoneNumber(complete), isEmpty);
    expect(validator.validatePhoneNumber(withoutCountry), {
      AuthFieldErrorEnum.invalidPhoneNumber,
    });
  });

  test('given a new password when validating '
      'then checks length and confirmation', () {
    expect(validator.validateNewPassword('secret', 'secret'), isEmpty);
    expect(validator.validateNewPassword('123', '456'), {
      AuthFieldErrorEnum.passwordTooShort,
      AuthFieldErrorEnum.passwordsDoNotMatch,
    });
  });
}
