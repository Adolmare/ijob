import 'package:dio/dio.dart';
import '../models/job_model.dart';
import '../../domain/entities/category.dart';

// Es buena práctica usar Exceptions específicas de la capa data.
class ServerException implements Exception {}

abstract class JobRemoteDataSource {
  /// Calls the /api/v1/jobs/nearby endpoint.
  ///
  /// Throws a [ServerException] for all error codes.
  Future<List<JobModel>> getNearbyJobs(double latitude, double longitude, double radius);
  Future<JobModel> postJob(JobModel job);
  Future<List<Category>> getCategories();
}

class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  final Dio dio;

  JobRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<JobModel>> getNearbyJobs(double latitude, double longitude, double radius) async {
    try {
      final response = await dio.get(
        '/jobs/nearby',
        queryParameters: {
          'lat': latitude,
          'lng': longitude,
          'radius': radius,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = response.data['results'] ?? [];
        return jsonList.map((json) => JobModel.fromJson(json)).toList();
      } else {
        throw ServerException();
      }
    } on DioException {
      throw ServerException();
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      final response = await dio.get('/categories');
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = response.data['results'] ?? response.data;
        return jsonList.map((json) => Category.fromJson(json)).toList();
      } else {
        throw ServerException();
      }
    } on DioException {
      throw ServerException();
    }
  }

  @override
  Future<JobModel> postJob(JobModel job) async {
    try {
      final response = await dio.post(
        '/jobs',
        data: {
          'title': job.title,
          'description': job.description,
          'category': job.category,
          'offered_price': job.offeredPrice,
          'lat': job.latitude,
          'lng': job.longitude,
        },
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return JobModel.fromJson(response.data);
      } else {
        throw ServerException();
      }
    } on DioException {
      throw ServerException();
    }
  }
}
