import 'package:fpdart/fpdart.dart';
import '../../core/error/failures.dart';
import '../entities/job.dart';
import '../entities/category.dart';

abstract class JobRepository {
  Future<Either<Failure, List<Category>>> getCategories();
  Future<Either<Failure, List<Job>>> getNearbyJobs(double latitude, double longitude, double radiusInKm);
  Future<Either<Failure, Job>> postJob(Job job);
  Future<Either<Failure, Job>> acceptJob(String jobId, String workerId);
}
