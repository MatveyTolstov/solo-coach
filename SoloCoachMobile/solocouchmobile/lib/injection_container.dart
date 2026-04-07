import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/exercise_remote_datasource.dart';
import 'data/datasources/profile_remote_datasource.dart';
import 'data/datasources/workout_calendar_remote_datasource.dart';
import 'data/datasources/workout_remote_datasource.dart';
import 'data/datasources/workout_session_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/exercise_repository_impl.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'data/repositories/workout_calendar_repository_impl.dart';
import 'data/repositories/workout_repository_impl.dart';
import 'data/repositories/workout_session_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/exercise_repository.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/repositories/workout_calendar_repository.dart';
import 'domain/repositories/workout_repository.dart';
import 'domain/repositories/workout_session_repository.dart';
import 'domain/usecases/auth/login_usecase.dart';
import 'domain/usecases/auth/register_usecase.dart';
import 'domain/usecases/exercise/get_exercise_by_id_usecase.dart';
import 'domain/usecases/exercise/get_exercises_page_usecase.dart';
import 'domain/usecases/exercise/get_exercises_usecase.dart';
import 'domain/usecases/profile/get_goals_usecase.dart';
import 'domain/usecases/profile/get_profile_usecase.dart';
import 'domain/usecases/profile/update_profile_usecase.dart';
import 'domain/usecases/workout/complete_workout_session_usecase.dart';
import 'domain/usecases/workout/get_workout_by_id_usecase.dart';
import 'domain/usecases/workout/get_workouts_page_usecase.dart';
import 'domain/usecases/workout/get_workouts_usecase.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/profile/profile_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  /// Счётчик: увеличить, чтобы экран календаря перезагрузил записи (IndexedStack не обновляется сам).
  sl.registerLazySingleton<ValueNotifier<int>>(() => ValueNotifier(0));

  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      sl(),
      onUnauthorized: () {
        // AuthBloc is registered later; this callback may fire only after app start.
        if (sl.isRegistered<AuthBloc>()) {
          sl<AuthBloc>().add(const AuthLogoutRequested());
        }
      },
    ),
  );
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<WorkoutRemoteDataSource>(
    () => WorkoutRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<WorkoutCalendarRemoteDataSource>(
    () => WorkoutCalendarRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<WorkoutSessionRemoteDataSource>(
    () => WorkoutSessionRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ExerciseRemoteDataSource>(
    () => ExerciseRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<WorkoutRepository>(
    () => WorkoutRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<WorkoutCalendarRepository>(
    () => WorkoutCalendarRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<WorkoutSessionRepository>(
    () => WorkoutSessionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ExerciseRepository>(
    () => ExerciseRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );

  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkoutsUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkoutsPageUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkoutByIdUseCase(sl()));
  sl.registerLazySingleton(() => CompleteWorkoutSessionUseCase(sl()));
  sl.registerLazySingleton(() => GetExercisesUseCase(sl()));
  sl.registerLazySingleton(() => GetExercisesPageUseCase(sl()));
  sl.registerLazySingleton(() => GetExerciseByIdUseCase(sl()));
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => GetGoalsUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));

  sl.registerFactory(
    () => ProfileCubit(
      sl(),
      sl(),
      sl(),
    ),
  );

  sl.registerLazySingleton(
    () => AuthBloc(
      loginUseCase: sl(),
      registerUseCase: sl(),
      authRepository: sl(),
    ),
  );
}
