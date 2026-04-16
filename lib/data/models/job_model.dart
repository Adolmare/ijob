import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/job.dart';

part 'job_model.freezed.dart';
part 'job_model.g.dart';

@freezed
class JobModel with _$JobModel {
  const JobModel._();

  const factory JobModel({
    required String id,
    required String title,
    required String description,
    required String category,
    required List<String> photos,
    @JsonKey(name: 'offered_price') required double offeredPrice,
    required double latitude,
    required double longitude,
    @JsonKey(name: 'status', defaultValue: JobStatus.pending)
    required JobStatus status,
    @JsonKey(name: 'worker_id') String? workerId,
  }) = _JobModel;

  factory JobModel.fromJson(Map<String, dynamic> json) => _$JobModelFromJson(json);

  Job toEntity() {
    return Job(
      id: id,
      title: title,
      description: description,
      category: category,
      photos: photos,
      offeredPrice: offeredPrice,
      latitude: latitude,
      longitude: longitude,
      status: status,
      workerId: workerId,
    );
  }

  factory JobModel.fromEntity(Job job) {
    return JobModel(
      id: job.id,
      title: job.title,
      description: job.description,
      category: job.category,
      photos: job.photos,
      offeredPrice: job.offeredPrice,
      latitude: job.latitude,
      longitude: job.longitude,
      status: job.status,
      workerId: job.workerId,
    );
  }
}
