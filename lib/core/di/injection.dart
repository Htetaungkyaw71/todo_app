import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../data/datasources/settings_local_data_source.dart';
import '../../data/datasources/task_local_data_source.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/get_tasks_for_date.dart';
import '../../domain/usecases/toggle_task_completion.dart';
import '../../domain/usecases/upsert_task.dart';
import '../../domain/usecases/watch_tasks.dart';
import '../../presentation/bloc/settings/settings_cubit.dart';
import '../../presentation/bloc/task/task_bloc.dart';
import '../services/encryption_service.dart';
import '../services/notification_service.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<GetIt> configureDependencies() async {
  await Hive.initFlutter();

  getIt
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      ),
    )
    ..registerLazySingleton<FlutterLocalNotificationsPlugin>(
      FlutterLocalNotificationsPlugin.new,
    )
    ..registerLazySingleton<EncryptionService>(
      () => AesEncryptionService(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<NotificationService>(
      () => LocalNotificationService(getIt<FlutterLocalNotificationsPlugin>()),
    )
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SecureSettingsLocalDataSource(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<TaskLocalDataSource>(
      () => HiveTaskLocalDataSource(getIt<EncryptionService>()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        getIt<SettingsLocalDataSource>(),
        getIt<NotificationService>(),
      ),
    )
    ..registerLazySingleton<TaskRepository>(
      () => TaskRepositoryImpl(
        getIt<TaskLocalDataSource>(),
        getIt<SettingsLocalDataSource>(),
        getIt<NotificationService>(),
      ),
    )
    ..registerFactory(() => WatchTasks(getIt<TaskRepository>()))
    ..registerFactory(() => GetTasks(getIt<TaskRepository>()))
    ..registerFactory(() => UpsertTask(getIt<TaskRepository>()))
    ..registerFactory(() => DeleteTask(getIt<TaskRepository>()))
    ..registerFactory(() => ToggleTaskCompletion(getIt<TaskRepository>()))
    ..registerFactory(GetTasksForDate.new)
    ..registerFactory(
      () => TaskBloc(
        watchTasks: getIt<WatchTasks>(),
        upsertTask: getIt<UpsertTask>(),
        deleteTask: getIt<DeleteTask>(),
        toggleCompletion: getIt<ToggleTaskCompletion>(),
      ),
    )
    ..registerFactory(() => SettingsCubit(getIt<SettingsRepository>()));

  await (getIt<TaskLocalDataSource>() as HiveTaskLocalDataSource).initialize();
  return getIt;
}
