import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../domain/entities/job.dart';

part 'post_job_event.freezed.dart';

@freezed
class PostJobEvent with _$PostJobEvent {
  const factory PostJobEvent.loadCategories() = _LoadCategories;
  const factory PostJobEvent.submitJob(Job job) = _SubmitJob;
}
