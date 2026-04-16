import 'package:freezed_annotation/freezed_annotation.dart';

part 'job.freezed.dart';

enum JobStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
}

@freezed
class Job with _$Job {
  const factory Job({
    required String id,
    required String title,
    required String description,
    required String category,
    required List<String> photos,
    required double offeredPrice,
    required double latitude,
    required double longitude,
    @Default(JobStatus.pending) JobStatus status,
    String? workerId,
  }) = _Job;
}
