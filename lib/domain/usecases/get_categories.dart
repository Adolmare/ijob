import 'package:fpdart/fpdart.dart';
import '../../core/error/failures.dart';
import '../entities/category.dart';
import '../repositories/job_repository.dart';

class GetCategories {
  final JobRepository repository;

  GetCategories(this.repository);

  Future<Either<Failure, List<Category>>> call() async {
    return await repository.getCategories();
  }
}
