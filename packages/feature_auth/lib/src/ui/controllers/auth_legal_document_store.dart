import 'package:flutter/foundation.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import '../../domain/entities/auth_legal_document_entity.dart';

class AuthLegalDocumentStore extends ChangeNotifier
    implements ValueListenable<AuthLegalDocumentStoreState> {
  AuthLegalDocumentStore();

  AuthLegalDocumentStoreState _state =
      const AuthLegalDocumentStoreState.initial();

  AuthLegalDocumentStoreState get state => _state;

  @override
  AuthLegalDocumentStoreState get value => _state;

  set state(AuthLegalDocumentStoreState value) {
    _state = value;
    notifyListeners();
  }
}

sealed class AuthLegalDocumentStoreState {
  const AuthLegalDocumentStoreState();

  const factory AuthLegalDocumentStoreState.initial() =
      AuthLegalDocumentStoreInitialState;

  const factory AuthLegalDocumentStoreState.loading(
    AuthLegalDocumentEntity document,
  ) = AuthLegalDocumentStoreLoadingState;

  const factory AuthLegalDocumentStoreState.success(
    AuthLegalDocumentEntity document,
    AuthLegalDocumentDisplayState display,
  ) = AuthLegalDocumentStoreSuccessState;

  const factory AuthLegalDocumentStoreState.failure(
    AuthFailureReasonEnum reason, {
    AuthLegalDocumentEntity? document,
  }) = AuthLegalDocumentStoreFailureState;
}

class AuthLegalDocumentStoreInitialState extends AuthLegalDocumentStoreState {
  const AuthLegalDocumentStoreInitialState();
}

class AuthLegalDocumentStoreLoadingState extends AuthLegalDocumentStoreState {
  const AuthLegalDocumentStoreLoadingState(this.document);

  final AuthLegalDocumentEntity document;
}

class AuthLegalDocumentStoreSuccessState extends AuthLegalDocumentStoreState {
  const AuthLegalDocumentStoreSuccessState(this.document, this.display);

  final AuthLegalDocumentEntity document;
  final AuthLegalDocumentDisplayState display;
}

/// Without a [document], the route named one that doesn't exist.
class AuthLegalDocumentStoreFailureState extends AuthLegalDocumentStoreState {
  const AuthLegalDocumentStoreFailureState(this.reason, {this.document});

  final AuthFailureReasonEnum reason;
  final AuthLegalDocumentEntity? document;
}

sealed class AuthLegalDocumentDisplayState {
  const AuthLegalDocumentDisplayState();

  const factory AuthLegalDocumentDisplayState.placeholder() =
      AuthLegalDocumentPlaceholderDisplayState;

  const factory AuthLegalDocumentDisplayState.markdown(String markdown) =
      AuthLegalDocumentMarkdownDisplayState;

  const factory AuthLegalDocumentDisplayState.webPage(Uri uri) =
      AuthLegalDocumentWebPageDisplayState;

  const factory AuthLegalDocumentDisplayState.openedInBrowser(Uri uri) =
      AuthLegalDocumentOpenedInBrowserDisplayState;
}

class AuthLegalDocumentPlaceholderDisplayState
    extends AuthLegalDocumentDisplayState {
  const AuthLegalDocumentPlaceholderDisplayState();
}

class AuthLegalDocumentMarkdownDisplayState
    extends AuthLegalDocumentDisplayState {
  const AuthLegalDocumentMarkdownDisplayState(this.markdown);

  final String markdown;
}

class AuthLegalDocumentWebPageDisplayState
    extends AuthLegalDocumentDisplayState {
  const AuthLegalDocumentWebPageDisplayState(this.uri);

  final Uri uri;
}

class AuthLegalDocumentOpenedInBrowserDisplayState
    extends AuthLegalDocumentDisplayState {
  const AuthLegalDocumentOpenedInBrowserDisplayState(this.uri);

  final Uri uri;
}
