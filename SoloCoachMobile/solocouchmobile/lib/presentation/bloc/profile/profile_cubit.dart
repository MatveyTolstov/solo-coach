import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/goal_entity.dart';
import '../../../domain/entities/profile_entity.dart';
import '../../../domain/params/profile_update_params.dart';
import '../../../domain/usecases/profile/get_goals_usecase.dart';
import '../../../domain/usecases/profile/get_profile_usecase.dart';
import '../../../domain/usecases/profile/update_profile_usecase.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileReady extends ProfileState {
  const ProfileReady(
    this.profile,
    this.goals, {
    this.lastError,
  });

  final ProfileEntity profile;
  final List<GoalEntity> goals;
  final String? lastError;

  ProfileReady copyWith({
    ProfileEntity? profile,
    List<GoalEntity>? goals,
    String? lastError,
    bool clearError = false,
  }) {
    return ProfileReady(
      profile ?? this.profile,
      goals ?? this.goals,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._getProfile,
    this._getGoals,
    this._updateProfile,
  ) : super(const ProfileInitial());

  final GetProfileUseCase _getProfile;
  final GetGoalsUseCase _getGoals;
  final UpdateProfileUseCase _updateProfile;

  Future<void> load() async {
    emit(const ProfileLoading());
    final profileResult = await _getProfile();
    await profileResult.fold(
      (f) async => emit(ProfileError(f.message ?? 'Не удалось загрузить профиль')),
      (profile) async {
        final goalsResult = await _getGoals();
        final goals = goalsResult.fold(
          (_) => <GoalEntity>[],
          (list) => list,
        );
        emit(ProfileReady(profile, goals));
      },
    );
  }

  Future<void> save(UpdateProfileParams params) async {
    final s = state;
    if (s is! ProfileReady) {
      return;
    }
    emit(ProfileReady(s.profile, s.goals, lastError: null));
    final result = await _updateProfile(params);
    result.fold(
      (f) => emit(s.copyWith(lastError: f.message ?? 'Ошибка сохранения')),
      (profile) => emit(ProfileReady(profile, s.goals)),
    );
  }
}
