import 'dart:async';

import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'flutterfire_auth_datasource.dart';
import 'flutterfire_failure_format.dart';

/// On Android and iOS the code arrives through `verifyPhoneNumber`'s callbacks;
/// on the web `signInWithPhoneNumber` shows an invisible reCAPTCHA first.
/// Both give a verification id, which `PhoneAuthProvider.credential` takes.
class FlutterFirePhoneDatasource {
  const FlutterFirePhoneDatasource(
    this.auth,
    this.accountDatasource, {
    required this.isWeb,
    this.codeTimeout = const Duration(seconds: 60),
    this.failureFormat = const FlutterFireFailureFormat(),
  });

  final FirebaseAuth auth;
  final FlutterFireAuthDatasource accountDatasource;
  final bool isWeb;
  final Duration codeTimeout;
  final FlutterFireFailureFormat failureFormat;

  Future<String> sendCode(String phoneNumber) async {
    await accountDatasource.applyLanguageCode();

    try {
      if (isWeb) {
        final confirmation = await auth.signInWithPhoneNumber(phoneNumber);

        return confirmation.verificationId;
      }

      return await _verifyOnDevice(phoneNumber);
    } on FirebaseAuthException catch (exception, stackTrace) {
      throw failureFormat.toAuthFailure(exception, stackTrace);
    }
  }

  Future<AuthUserEntity> signInWithCode(String verificationId, String code) {
    return accountDatasource.signInWithCredential(
      PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      ),
    );
  }

  Future<String> _verifyOnDevice(String phoneNumber) async {
    final verificationIdCompleter = Completer<String>();

    await auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: codeTimeout,
      verificationCompleted: (_) {},
      codeAutoRetrievalTimeout: (_) {},
      codeSent: (verificationId, _) {
        if (verificationIdCompleter.isCompleted == false) {
          verificationIdCompleter.complete(verificationId);
        }
      },
      verificationFailed: (exception) {
        if (verificationIdCompleter.isCompleted == false) {
          verificationIdCompleter.completeError(
            failureFormat.toAuthFailure(exception, StackTrace.current),
          );
        }
      },
    );

    return verificationIdCompleter.future;
  }
}
