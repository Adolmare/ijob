import 'package:fpdart/fpdart.dart';
import '../../core/error/failures.dart';
import '../entities/job.dart';
import '../repositories/job_repository.dart';

class CreateJob {
  final JobRepository repository;

  CreateJob(this.repository);

  Future<Either<Failure, Job>> call(Job job) async {
    return await repository.postJob(job);
  }
}
