import 'package:equatable/equatable.dart';

class GithubUserDetail extends Equatable {
  const GithubUserDetail({
    required this.id,
    required this.login,
    required this.avatarUrl,
    required this.htmlUrl,
    this.name,
    this.bio,
    this.company,
    this.location,
    this.blog,
    this.email,
    this.twitterUsername,
    this.type,
    this.publicRepos = 0,
    this.publicGists = 0,
    this.followers = 0,
    this.following = 0,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String login;
  final String avatarUrl;
  final String htmlUrl;
  final String? name;
  final String? bio;
  final String? company;
  final String? location;
  final String? blog;
  final String? email;
  final String? twitterUsername;
  final String? type;
  final int publicRepos;
  final int publicGists;
  final int followers;
  final int following;
  final String? createdAt;
  final String? updatedAt;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name!.trim() : login;

  @override
  List<Object?> get props => [
        id,
        login,
        avatarUrl,
        htmlUrl,
        name,
        bio,
        company,
        location,
        blog,
        email,
        twitterUsername,
        type,
        publicRepos,
        publicGists,
        followers,
        following,
        createdAt,
        updatedAt,
      ];
}
