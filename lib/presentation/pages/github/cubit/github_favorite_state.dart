import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_github.dart';

sealed class GithubFavoriteState extends Equatable {
  const GithubFavoriteState();

  @override
  List<Object?> get props => [];
}

final class GithubFavoriteLoading extends GithubFavoriteState {
  const GithubFavoriteLoading();
}

final class GithubFavoriteEmpty extends GithubFavoriteState {
  const GithubFavoriteEmpty();
}

final class GithubFavoriteLoaded extends GithubFavoriteState {
  const GithubFavoriteLoaded(this.users);
  final List<UserGithub> users;

  @override
  List<Object?> get props => [users];
}

final class GithubFavoriteError extends GithubFavoriteState {
  const GithubFavoriteError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
