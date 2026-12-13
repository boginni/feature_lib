import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../auth/sandbox/app_sandbox_inbox_widget.dart';
import 'controllers/app_controller.dart';
import 'extensions/theme_data_extensions.dart';
import 'extensions/appearance_settings_extensions.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
    required this.sandboxInboxController,
  });

  final AppController controller;

  /// Null unless the app signs in against the sandbox.
  final SandboxInboxController? sandboxInboxController;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: widget.controller.saveSettings,
      onExitRequested: onExitRequested,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        init();
      },
    );
  }

  void init() {}

  Future<AppExitResponse> onExitRequested() async {
    await widget.controller.saveSettings();

    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  ThemeData get lightTheme =>
      ThemeData.light(useMaterial3: true).withAppTheme();

  ThemeData get darkTheme => ThemeData.dark(useMaterial3: true).withAppTheme();

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;
    final sandboxInboxController = widget.sandboxInboxController;

    return StreamBuilder(
      stream: settings.changes,
      builder: (context, snapshot) {
        return MaterialApp.router(
          title: 'App Template',
          locale: settings.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ThemeRegistryWidget(
              lightTheme: lightTheme,
              darkTheme: darkTheme,
              child: sandboxInboxController == null
                  ? child ?? const Offstage()
                  : AppSandboxInboxWidget(
                      controller: sandboxInboxController,
                      router: widget.controller.appRoutes.routes,
                      child: child ?? const Offstage(),
                    ),
            );
          },
        );
      },
    );
  }
}
