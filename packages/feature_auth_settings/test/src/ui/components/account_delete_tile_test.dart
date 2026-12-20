import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_texts.dart';

void main() {
  testWidgets(
    'given the delete row alone on a page when confirmed then deletes the account',
    (tester) async {
      final backend = SandboxAuthDatasource(
        SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
        onMessageSent: (message) {},
        store: SandboxAuthStore(),
      );
      final adapter = createSandboxAuthAdapter(
        InMemoryAuthSessionDatasource(),
        backend,
      );
      final store = AccountSettingsStore();
      addTearDown(store.dispose);
      final controller = AccountSettingsController(adapter, store: store);
      await adapter.emailPassword!.signUp('ana@example.com', 'secret1');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return AccountDeleteTile(
                  texts: fakeAccountSettingsTexts,
                  onTap: () async {
                    final isConfirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return const DeleteAccountDialog(
                          texts: fakeAccountSettingsTexts,
                        );
                      },
                    );

                    if (isConfirmed ?? false) {
                      await controller.deleteAccount();
                    }
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('signOut'), findsNothing);

      await tester.tap(find.text('deleteAccount'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('deleteAccount').last);
      await tester.pumpAndSettle();

      expect((await adapter.session.currentUser()).success, isNull);
    },
  );
}
