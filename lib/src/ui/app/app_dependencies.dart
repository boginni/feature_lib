import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_firebase/feature_auth_firebase.dart';
import 'package:feature_auth_sandbox/feature_auth_sandbox.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/environment_settings.dart';
import '../../domain/repositories/device_runtime_repository.dart';
import '../../domain/repositories/shorten_url_repository.dart';
import '../../external/datasources/device_runtime_datasource.dart';
import '../../external/datasources/shorten_url_datasource.dart';
import '../../external/interceptors/dio_failure_handling_interceptor.dart';
import '../../external/stores/shorten_url_history_store.dart';
import '../../external/repositories/device_runtime_repository_impl.dart';
import '../../external/repositories/shorten_url_repository_impl.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _registerAll(_app);
  }

  static void _registerAll(GetIt i) {
    const environment = EnvironmentSettings();

    i.registerSingleton(environment);

    final dio = Dio();

    dio.interceptors.add(DioFailureHandlingInterceptor(environment));

    i.registerSingleton(dio);

    i.registerLazySingleton(ShortenUrlHistoryStore.new);

    i.registerFactory(
      () => ShortenUrlDatasource(
        dio,
        i.get(),
      ),
    );

    i.registerFactory(
      () => const DeviceRuntimeDatasource(),
    );

    i.registerFactory<DeviceRuntimeRepository>(
      () => DeviceRuntimeRepositoryImpl(
        i.get(),
      ),
    );

    i.registerFactory<ShortenUrlRepository>(
      () => ShortenUrlRepositoryImpl(i.get()),
    );

    i.registerFactory<SettingsDatasource>(() {
      final preferences = SharedPreferencesAsync();

      return JsonTextSettingsDatasource(
        readText: () => preferences.getString('settings'),
        writeText: (text) => preferences.setString('settings', text),
      );
    });

    i.registerLazySingleton(
      () => Settings(i.get(), plugins: const [AppearanceSettings()]),
    );

    i.registerFactory<UrlOpener>(() => const UrlLauncherUrlOpener());

    i.registerFactory<AuthLegalDocumentRepository>(
      () => const AssetAuthLegalDocumentRepository(),
    );

    i.registerLazySingleton<AuthAdapter>(
      environment.usesSandboxAuth
          ? _createSandboxAuth
          : () => _createFirebaseAuth(environment),
    );
  }

  static AuthAdapter _createSandboxAuth() {
    final preferences = SharedPreferencesAsync();

    return createSandboxAuthAdapter(
      PreferencesAuthSessionDatasource(
        preferences,
        storageKey: 'sandbox_auth_session',
      ),
      SandboxAuthDatasource(
        SandboxAccountsDatasource(
          PreferencesAuthSessionDatasource(
            preferences,
            storageKey: 'sandbox_auth_accounts',
          ),
        ),
        verifiesEmailOnSignUp: true,
        responseDelay: const Duration(milliseconds: 500),
        store: SandboxAuthStore(),
      ),
    );
  }

  static AuthAdapter _createFirebaseAuth(EnvironmentSettings environment) {
    return createFirebaseAuthAdapter(
      Dio(),
      PreferencesAuthSessionDatasource(SharedPreferencesAsync()),
      settings: FirebaseAuthSettingsEntity(
        apiKey: environment.firebaseApiKey,
        emulatorHost: environment.authEmulatorHost,
      ),
    );
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
