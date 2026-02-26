import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/user_model.dart';
import '../../../data/services/local_storage_service.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final LocalStorageService localStorageService;

  UserBloc({required this.localStorageService}) : super(UserInitial()) {
    on<LoadUser>(_onLoadUser);
    on<UpdateUserScore>(_onUpdateUserScore);
    on<ResetUser>(_onResetUser);
  }

  void _onLoadUser(LoadUser event, Emitter<UserState> emit) {
    final savedUser = localStorageService.getUser();
    final normalizedUser = _normalizeUser(savedUser ?? UserModel.defaultUser);
    emit(UserLoaded(normalizedUser));
  }

  Future<void> _onUpdateUserScore(
    UpdateUserScore event,
    Emitter<UserState> emit,
  ) async {
    if (state is UserLoaded) {
      final currentUser = (state as UserLoaded).user;
      final updatedUser = currentUser.copyWith(
        totalScore: currentUser.totalScore + event.scoreToAdd,
        quizzesTaken: event.quizCompleted
            ? currentUser.quizzesTaken + 1
            : currentUser.quizzesTaken,
      );
      await localStorageService.saveUser(updatedUser);
      emit(UserLoaded(updatedUser));
    }
  }

  void _onResetUser(ResetUser event, Emitter<UserState> emit) {
    final defaultUser = UserModel.defaultUser;
    localStorageService.saveUser(defaultUser);
    emit(UserLoaded(defaultUser));
  }

  UserModel _normalizeUser(UserModel user) {
    final avatarUrl = user.avatarUrl.trim();
    final isLegacyAvatar =
        avatarUrl.isEmpty || avatarUrl.contains('i.pravatar.cc');

    if (!isLegacyAvatar) {
      return user;
    }

    final normalized = user.copyWith(avatarUrl: UserModel.defaultAvatarUrl);
    localStorageService.saveUser(normalized);
    return normalized;
  }
}
