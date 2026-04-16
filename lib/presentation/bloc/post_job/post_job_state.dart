import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../domain/entities/job.dart';
import '../../../domain/entities/category.dart';

part 'post_job_state.freezed.dart';

@freezed
class PostJobState with _$PostJobState {
  const factory PostJobState.initial({
    @Default([]) List<Category> categories,
  }) = _Initial;
  
  const factory PostJobState.loadingCategories() = _LoadingCategories;
  
  const factory PostJobState.categoriesLoaded(List<Category> categories) = _CategoriesLoaded;
  
  const factory PostJobState.submitting({
    required List<Category> categories,
  }) = _Submitting;
  
  const factory PostJobState.success(Job job) = _Success;
  
  const factory PostJobState.error(String message, {
    @Default([]) List<Category> categories,
  }) = _Error;
}
