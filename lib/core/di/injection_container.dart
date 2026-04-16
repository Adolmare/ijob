import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/env_config.dart';
import '../network/auth_interceptor.dart';
import '../../core/services/location_service.dart';
import '../../data/datasources/job_remote_data_source.dart';
import '../../data/repositories/job_repository_impl.dart';
import '../../domain/repositories/job_repository.dart';
import '../../domain/usecases/get_nearby_jobs.dart';
import '../../domain/usecases/create_job.dart';
import '../../domain/usecases/get_categories.dart';
import '../../presentation/bloc/map_bloc.dart';
import '../../presentation/bloc/post_job/post_job_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  /**
   * Features - Jobs
   */
  sl.registerFactory(
    () => MapBloc(getNearbyJobs: sl(), locationService: sl()),
  );
  sl.registerFactory(
    () => PostJobBloc(createJob: sl(), getCategories: sl()),
  );

  // Services
  sl.registerLazySingleton(() => LocationService());

  // Use cases
  sl.registerLazySingleton(() => GetNearbyJobs(sl()));
  sl.registerLazySingleton(() => CreateJob(sl()));
  sl.registerLazySingleton(() => GetCategories(sl()));

  // Repositories
  sl.registerLazySingleton<JobRepository>(
    () => JobRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<JobRemoteDataSource>(
    () => JobRemoteDataSourceImpl(dio: sl()),
  );

  /**
   * External
   */
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton(() => AuthInterceptor(secureStorage: sl()));

  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(BaseOptions(
      baseUrl: EnvConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
    
    // Add custom interceptors
    dio.interceptors.add(sl<AuthInterceptor>());
    return dio;
  });
}
