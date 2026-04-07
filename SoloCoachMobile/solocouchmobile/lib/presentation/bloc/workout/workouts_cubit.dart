import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/workout_entity.dart';
import '../../../domain/usecases/workout/get_workouts_page_usecase.dart';

sealed class WorkoutsState {
  const WorkoutsState();
}

final class WorkoutsInitial extends WorkoutsState {
  const WorkoutsInitial();
}

final class WorkoutsLoading extends WorkoutsState {
  const WorkoutsLoading();
}

final class WorkoutsLoaded extends WorkoutsState {
  const WorkoutsLoaded({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.typeWorkoutFilter,
    this.complexityFilter,
  });

  final List<WorkoutEntity> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? typeWorkoutFilter;
  final String? complexityFilter;

  WorkoutsLoaded copyWith({
    List<WorkoutEntity>? items,
    int? totalCount,
    int? page,
    int? pageSize,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? typeWorkoutFilter,
    String? complexityFilter,
  }) {
    return WorkoutsLoaded(
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      typeWorkoutFilter: typeWorkoutFilter ?? this.typeWorkoutFilter,
      complexityFilter: complexityFilter ?? this.complexityFilter,
    );
  }
}

final class WorkoutsError extends WorkoutsState {
  const WorkoutsError(this.message);

  final String message;
}

class WorkoutsCubit extends Cubit<WorkoutsState> {
  WorkoutsCubit(this._getPage) : super(const WorkoutsInitial());

  final GetWorkoutsPageUseCase _getPage;

  static const int _pageSize = 5;

  String? _search;
  String? _typeWorkout;
  String? _complexity;

  Future<void> load() => _refresh();

  Future<void> refresh() => _refresh();

  Future<void> applyFilters({
    required String searchText,
    String? typeWorkout,
    String? complexity,
  }) async {
    _search = searchText.trim().isEmpty ? null : searchText.trim();
    _typeWorkout =
        typeWorkout == null || typeWorkout.trim().isEmpty ? null : typeWorkout.trim();
    _complexity = complexity == null || complexity.trim().isEmpty
        ? null
        : complexity.trim();
    await _refresh();
  }

  Future<void> _refresh() async {
    emit(const WorkoutsLoading());
    final result = await _getPage(
      page: 1,
      pageSize: _pageSize,
      search: _search,
      typeWorkout: _typeWorkout,
      complexity: _complexity,
    );
    result.fold(
      (f) => emit(WorkoutsError(f.message ?? 'Не удалось загрузить тренировки')),
      (p) => emit(
        WorkoutsLoaded(
          items: p.items,
          totalCount: p.totalCount,
          page: p.page,
          pageSize: p.pageSize,
          hasMore: p.hasMore,
          searchQuery: _search ?? '',
          typeWorkoutFilter: _typeWorkout,
          complexityFilter: _complexity,
        ),
      ),
    );
  }

  Future<void> loadMore() async {
    final s = state;
    if (s is! WorkoutsLoaded) {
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
      typeWorkout: _typeWorkout,
      complexity: _complexity,
    );
    result.fold(
      (_) {
        emit(s.copyWith(isLoadingMore: false));
      },
      (p) {
        emit(
          WorkoutsLoaded(
            items: [...s.items, ...p.items],
            totalCount: p.totalCount,
            page: p.page,
            pageSize: p.pageSize,
            hasMore: p.hasMore,
            isLoadingMore: false,
            searchQuery: _search ?? '',
            typeWorkoutFilter: _typeWorkout,
            complexityFilter: _complexity,
          ),
        );
      },
    );
  }

}
