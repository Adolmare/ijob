import 'package:fpdart/fpdart.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/job_repository.dart';
import '../models/job_model.dart';

import '../datasources/job_remote_data_source.dart';

class JobRepositoryImpl implements JobRepository {
  final JobRemoteDataSource remoteDataSource;

  JobRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Job>>> getNearbyJobs(double latitude, double longitude, double radiusInKm) async {
    try {
      final remoteJobs = await remoteDataSource.getNearbyJobs(latitude, longitude, radiusInKm);
      // Mapeamos de Data(JobModel) a Domain(Job)
      final jobs = remoteJobs.map((model) => model.toEntity()).toList();
      return Right(jobs);
    } on ServerException {
      return const Left(ServerFailure('Hubo un error contactando al servidor.'));
    } catch (e) {
      return const Left(ServerFailure('Ocurrió un error inesperado al leer los trabajos.'));
    }
  }

  @override
  Future<Either<Failure, Job>> postJob(Job job) async {
    try {
      final jobModel = JobModel.fromEntity(job);
      final createdModel = await remoteDataSource.postJob(jobModel);
      return Right(createdModel.toEntity());
    } on ServerException {
      return const Left(ServerFailure('Hubo un error al publicar el trabajo.'));
    } catch (e) {
      return const Left(ServerFailure('Ocurrió un error inesperado al publicar.'));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final categories = await remoteDataSource.getCategories();
      return Right(categories);
    } on ServerException {
      return const Left(ServerFailure('Hubo un error al cargar las categorías.'));
    } catch (e) {
      return const Left(ServerFailure('Ocurrió un error inesperado al cargar categorías.'));
    }
  }

  @override
  Future<Either<Failure, Job>> acceptJob(String jobId, String workerId) async {
    return const Left(ServerFailure('Endpoint no implementado'));
  }
}
