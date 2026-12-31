import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/core/result.dart';
import '../../../../domain/usecases/github_usecases.dart';
import 'github_detail_state.dart';

class GithubDetailCubit extends Cubit<GithubDetailState> {
  final GithubUseCases githubUseCases;
  StreamSubscription<bool>? _favoriteSub;

  GithubDetailCubit({required this.githubUseCases})
      : super(const GithubDetailLoading());

  Future<void> loadDetail(String username) async {
    if (username.trim().isEmpty) {
      emit(const GithubDetailError('Username is missing'));
      return;
    }
    emit(const GithubDetailLoading());
    await _favoriteSub?.cancel();

    final result = await githubUseCases.detailUser(username);
    switch (result) {
      case Success(data: final detail):
        final initialFavorite = githubUseCases.getUserLocal(detail.id) != null;
        emit(
          GithubDetailLoaded(
            detail: detail,
            isFavorite: initialFavorite,
          ),
        );
        _favoriteSub = githubUseCases.watchIsFavorite(detail.id).listen(
          (isFavorite) {
            final current = state;
            if (current is GithubDetailLoaded &&
                current.isFavorite != isFavorite) {
              emit(
                current.copyWith(
                  isFavorite: isFavorite,
                  clearFeedback: true,
                ),
              );
            }
          },
        );
      case Failure(message: final message):
        emit(GithubDetailError(message));
    }
  }

  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! GithubDetailLoaded) return;

    final saved = await githubUseCases.toggleFavorite(
      current.detail,
      current.isFavorite,
    );
    emit(
      current.copyWith(
        isFavorite: saved,
        feedbackMessage: saved
            ? 'Added ${current.detail.login} to favorites'
            : 'Removed ${current.detail.login} from favorites',
      ),
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is GithubDetailLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedback: true));
    }
  }

  @override
  Future<void> close() async {
    await _favoriteSub?.cancel();
    return super.close();
  }
}
