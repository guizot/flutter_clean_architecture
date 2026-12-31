import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/user_github.dart';
import '../../../../domain/usecases/github_usecases.dart';
import 'github_favorite_state.dart';

class GithubFavoriteCubit extends Cubit<GithubFavoriteState> {
  final GithubUseCases githubUseCases;
  StreamSubscription<List<UserGithub>>? _favoritesSub;

  GithubFavoriteCubit({required this.githubUseCases})
      : super(const GithubFavoriteLoading());

  void watchFavorites() {
    _favoritesSub?.cancel();
    emit(const GithubFavoriteLoading());
    _favoritesSub = githubUseCases.watchAllUserLocal().listen(
      (users) {
        if (users.isEmpty) {
          emit(const GithubFavoriteEmpty());
        } else {
          emit(GithubFavoriteLoaded(users));
        }
      },
      onError: (Object error) {
        emit(GithubFavoriteError(error.toString()));
      },
    );
  }

  Future<void> refresh() async {
    final users = githubUseCases.getAllUserLocal();
    if (users.isEmpty) {
      emit(const GithubFavoriteEmpty());
    } else {
      emit(GithubFavoriteLoaded(users));
    }
  }

  Future<void> deleteFavorite(UserGithub user) async {
    await githubUseCases.deleteUserLocal(user.id);
  }

  Future<void> restoreFavorite(UserGithub user) async {
    await githubUseCases.saveUserLocal(user);
  }

  @override
  Future<void> close() async {
    await _favoritesSub?.cancel();
    return super.close();
  }
}
