import 'package:equatable/equatable.dart';
import '../../../../domain/entities/github_user_detail.dart';

sealed class GithubDetailState extends Equatable {
  const GithubDetailState();

  @override
  List<Object?> get props => [];
}

final class GithubDetailLoading extends GithubDetailState {
  const GithubDetailLoading();
}

final class GithubDetailLoaded extends GithubDetailState {
  const GithubDetailLoaded({
    required this.detail,
    required this.isFavorite,
    this.feedbackMessage,
  });

  final GithubUserDetail detail;
  final bool isFavorite;
  final String? feedbackMessage;

  GithubDetailLoaded copyWith({
    GithubUserDetail? detail,
    bool? isFavorite,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return GithubDetailLoaded(
      detail: detail ?? this.detail,
      isFavorite: isFavorite ?? this.isFavorite,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [detail, isFavorite, feedbackMessage];
}

final class GithubDetailError extends GithubDetailState {
  const GithubDetailError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
