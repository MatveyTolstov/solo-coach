import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/exercise_entity.dart';
import '../../../domain/usecases/exercise/get_exercises_page_usecase.dart';

sealed class ExercisesState {
  const ExercisesState();
}

final class ExercisesInitial extends ExercisesState {
  const ExercisesInitial();
}

final class ExercisesLoading extends ExercisesState {
  const ExercisesLoading();
}

final class ExercisesLoaded extends ExercisesState {
  const ExercisesLoaded({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.complexityFilter,
  });

  final List<ExerciseEntity> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? complexityFilter;

  ExercisesLoaded copyWith({
    List<ExerciseEntity>? items,
    int? totalCount,
    int? page,
    int? pageSize,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? complexityFilter,
  }) {
    return ExercisesLoaded(
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      complexityFilter: complexityFilter ?? this.complexityFilter,
    );
  }
}

final class ExercisesError extends ExercisesState {
  const ExercisesError(this.message);

  final String message;
}

class ExercisesCubit extends Cubit<ExercisesState> {
  ExercisesCubit(this._getPage) : super(const ExercisesInitial());

  final GetExercisesPageUseCase _getPage;

  static const int _pageSize = 5;

  String? _search;
  String? _complexity;

  Future<void> load() => _refresh();

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    emit(const ExercisesLoading());
    final result = await _getPage(
      page: 1,
      pageSize: _pageSize,
      search: _search,
      complexity: _complexity,
    );
    result.fold(
      (f) => emit(ExercisesError(f.message ?? 'Не удалось загрузить упражнения')),
      (p) => emit(
        ExercisesLoaded(
          items: p.items,
          totalCount: p.totalCount,
          page: p.page,
          pageSize: p.pageSize,
          hasMore: p.hasMore,
          searchQuery: _search ?? '',
          complexityFilter: _complexity,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    final s = state;
    if (s is! ExercisesLoaded) {
      return;
    }
    if (!s.hasMore || s.isLoadingMore) {
      return;
    }
    emit(s.copyWith(isLoadingMore: true));
    final nextPage = s.page + 1;
    final result = await _getPage(
      page: nextPage,
      pageSize: _pageSize,
      search: _search,
      complexity: _complexity,
    );
    result.fold(
      (_) {
        emit(s.copyWith(isLoadingMore: false));
      },
      (p) {
        emit(
          ExercisesLoaded(
            items: [...s.items, ...p.items],
            totalCount: p.totalCount,
            page: p.page,
            pageSize: p.pageSize,
            hasMore: p.hasMore,
            isLoadingMore: false,
            searchQuery: _search ?? '',
            complexityFilter: _complexity,
          ),
        );
      },
    );
  }

  Future<void> applyFilters({
    required String searchText,
    String? complexity,
  }) async {
    _search = searchText.trim().isEmpty ? null : searchText.trim();
    _complexity =
        complexity == null || complexity.trim().isEmpty ? null : complexity.trim();
    await _refresh();
  }
}
