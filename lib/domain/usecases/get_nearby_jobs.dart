import 'package:fpdart/fpdart.dart';
import '../../core/error/failures.dart';
import '../entities/job.dart';
import '../repositories/job_repository.dart';

class GetNearbyJobs {
  final JobRepository repository;

  GetNearbyJobs(this.repository);

  Future<Either<Failure, List<Job>>> call({
    required double latitude,
    required double longitude,
    required double radiusInKm,
  }) async {
    return await repository.getNearbyJobs(latitude, longitude, radiusInKm);
  }
}
