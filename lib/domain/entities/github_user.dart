import 'package:equatable/equatable.dart';

class GithubUser extends Equatable {
  const GithubUser({
    required this.id,
    required this.login,
    required this.avatarUrl,
    required this.htmlUrl,
  });

  final int id;
  final String login;
  final String avatarUrl;
  final String htmlUrl;

  @override
  List<Object?> get props => [id, login, avatarUrl, htmlUrl];
}

class GithubSearchPage extends Equatable {
  const GithubSearchPage({
    required this.items,
    required this.totalCount,
    required this.incompleteResults,
  });

  final List<GithubUser> items;
  final int totalCount;
  final bool incompleteResults;

  @override
  List<Object?> get props => [items, totalCount, incompleteResults];
}
