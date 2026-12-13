import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/domain/environment_settings.dart';
import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_routes.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final environment = AppDependencies.get<EnvironmentSettings>();
  final settings = AppDependencies.get<Settings>();

  final loadResult = await settings.load();

  settings.failures.listen((failure) => failure.throwError());

  final controller = AppController(
    settings,
    appRoutes: AppRoutes(initialPath: environment.initialPath),
  );

  AppDependencies.registerSingleton(controller);

  runApp(
    AppWidget(
      controller: controller,
      sandboxInboxController: environment.usesSandboxAuth
          ? AppDependencies.get()
          : null,
    ),
  );

  if (loadResult.isFailure) {
    loadResult.failure.throwError();
  }
}
