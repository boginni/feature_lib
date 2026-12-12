import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';

import 'src/domain/environment.dart';
import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_routes.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final settings = AppDependencies.get<Settings>();
  settings.failures.listen((failure) => failure.throwError());
  await settings.load();

  runApp(
    AppWidget(
      controller: AppController(
        settings,
        appRoutes: AppRoutes(initialPath: Environment.initialPath),
      ),
    ),
  );
}
