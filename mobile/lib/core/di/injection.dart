import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:moc_mobile/core/network/auth_session_store.dart';
import 'package:moc_mobile/core/network/dio_client.dart';
import 'package:moc_mobile/data/data_source/app_preferences.dart';
import 'package:moc_mobile/data/data_source/auth/auth_remote_data_source.dart';
import 'package:moc_mobile/data/data_source/auth/auth_remote_data_source_impl.dart';
import 'package:moc_mobile/data/data_source/auth/auth_session_store_impl.dart';
import 'package:moc_mobile/data/data_source/handoff/handoff_data_source.dart';
import 'package:moc_mobile/data/data_source/handoff/handoff_data_source_impl.dart';
import 'package:moc_mobile/data/repositories/auth_repository_impl.dart';
import 'package:moc_mobile/data/repositories/handoff_repository_impl.dart';
import 'package:moc_mobile/domain/repositories/auth_repository.dart';
import 'package:moc_mobile/domain/repositories/handoff_repository.dart';
import 'package:moc_mobile/domain/use_cases/clear_app_data_use_case.dart';
import 'package:moc_mobile/domain/use_cases/handoff/handoff_use_case.dart';
import 'package:moc_mobile/domain/use_cases/session/clear_session_use_case.dart';
import 'package:moc_mobile/domain/use_cases/session/get_session_use_case.dart';
import 'package:moc_mobile/domain/use_cases/session/save_session_use_case.dart';
import 'package:moc_mobile/domain/use_cases/sign_in/sign_in_use_case.dart';
import 'package:moc_mobile/presentation/auth/bloc/sign_in_bloc.dart';
import 'package:moc_mobile/presentation/home/bloc/home_bloc.dart';
import 'package:moc_mobile/presentation/moc_video/bloc/moc_video_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => prefs);
  sl.registerLazySingleton<AppPreferences>(() => AppPreferences(sl()));

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  );

  sl.registerLazySingleton<AuthSessionStore>(
    () => AuthSessionStoreImpl(sl()),
  );

  sl.registerLazySingleton<Dio>(() => createDio(sessionStore: sl()));

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      sessionStore: sl(),
    ),
  );

  sl.registerLazySingleton<HandoffDataSource>(
    () => HandoffDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<HandoffRepository>(
    () => HandoffRepositoryImpl(handoffDataSource: sl()),
  );

  /// Register use cases
  sl.registerLazySingleton(() => SignInUseCase(authRepository: sl()));
  sl.registerLazySingleton(() => SaveSessionUseCase(sl()));
  sl.registerLazySingleton(() => GetSessionUseCase(sl()));
  sl.registerLazySingleton(() => ClearSessionUseCase(sl()));
  sl.registerLazySingleton(
    () => ClearAppDataUseCase(
      authRepository: sl(),
      appPreferences: sl(),
      secureStorage: sl(),
    ),
  );
  sl.registerLazySingleton(() => HandoffUseCase(handoffRepository: sl()));

  /// Register blocs
  sl.registerFactory(
    () => SignInBloc(
      loginUseCase: sl(),
      saveSessionUseCase: sl(),
      appPreferences: sl(),
    ),
  );
  sl.registerFactory(() => HomeBloc(handoffUseCase: sl()));
  sl.registerFactory(() => MocVideoBloc(handoffUseCase: sl()));
}
