import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/usecases/create_job.dart';
import '../../../domain/usecases/get_categories.dart';
import 'post_job_event.dart';
import 'post_job_state.dart';

class PostJobBloc extends Bloc<PostJobEvent, PostJobState> {
  final CreateJob createJob;
  final GetCategories getCategories;

  List<Category> _currentCategories = [];

  PostJobBloc({
    required this.createJob,
    required this.getCategories,
  }) : super(const PostJobState.initial()) {
    on<_LoadCategories>(_onLoadCategories);
    on<_SubmitJob>(_onSubmitJob);
  }

  Future<void> _onLoadCategories(
    _LoadCategories event,
    Emitter<PostJobState> emit,
  ) async {
    emit(const PostJobState.loadingCategories());
    final result = await getCategories();
    result.fold(
      (failure) => emit(PostJobState.error(failure.message, categories: _currentCategories)),
      (categories) {
        _currentCategories = categories;
        emit(PostJobState.categoriesLoaded(categories));
      },
    );
  }

  Future<void> _onSubmitJob(
    _SubmitJob event,
    Emitter<PostJobState> emit,
  ) async {
    emit(PostJobState.submitting(categories: _currentCategories));
    final result = await createJob(event.job);
    result.fold(
      (failure) => emit(PostJobState.error(failure.message, categories: _currentCategories)),
      (job) => emit(PostJobState.success(job)),
    );
  }
}
