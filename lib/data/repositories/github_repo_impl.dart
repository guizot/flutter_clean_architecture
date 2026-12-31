import 'package:dio/dio.dart';
import '../../../domain/core/result.dart';
import '../../../domain/entities/github_user.dart';
import '../../../domain/entities/github_user_detail.dart';
import '../../../domain/entities/user_github.dart';
import '../../../domain/repositories/github_repo.dart';
import '../data_source/local/hive_data_source.dart';
import '../data_source/remote/github_data_source.dart';
import '../models/user.dart';
import '../models/user_detail.dart';
import '../models/user_github_hive_model.dart';

class GithubRepoImpl implements GithubRepo {
  final GithubDataSource githubDataSource;
  final HiveDataSource hiveDataSource;

  GithubRepoImpl({
    required this.githubDataSource,
    required this.hiveDataSource,
  });

  @override
  Future<Result<GithubSearchPage>> searchUser({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    try {
      final httpResponse = await githubDataSource.searchUser(
        queries: {
          'q': query,
          'per_page': pageSize,
          'page': page,
        },
      );
      if (httpResponse.response.statusCode == 200) {
        final wrapper = httpResponse.data;
        final items = (wrapper.items ?? <User>[])
            .map(_mapUserToDomain)
            .toList(growable: false);
        return Success(
          GithubSearchPage(
            items: items,
            totalCount: wrapper.totalCount ?? items.length,
            incompleteResults: wrapper.incompleteResults ?? false,
          ),
        );
      }
      return Failure(
        'GitHub search failed (HTTP ${httpResponse.response.statusCode})',
      );
    } on DioException catch (e) {
      return Failure(e.message ?? 'Network error while searching users', e);
    } catch (e) {
      return Failure('Unexpected error while searching users: $e', e);
    }
  }

  @override
  Future<Result<GithubUserDetail>> detailUser(String username) async {
    try {
      final httpResponse =
          await githubDataSource.detailUser(username: username);
      if (httpResponse.response.statusCode == 200) {
        return Success(_mapDetailToDomain(httpResponse.data));
      }
      return Failure(
        'Failed to load user "$username" (HTTP ${httpResponse.response.statusCode})',
      );
    } on DioException catch (e) {
      return Failure(e.message ?? 'Network error while loading user detail', e);
    } catch (e) {
      return Failure('Unexpected error while loading user detail: $e', e);
    }
  }

  @override
  List<UserGithub> getAllUserLocal() {
    return hiveDataSource.userGithubBox.values
        .map((model) => model.toDomain())
        .toList(growable: false);
  }

  @override
  Stream<List<UserGithub>> watchAllUserLocal() {
    return hiveDataSource.watchAllUsers().map(
          (models) => models.map((m) => m.toDomain()).toList(growable: false),
        );
  }

  @override
  UserGithub? getUserLocal(int key) {
    return hiveDataSource.userGithubBox.get(key)?.toDomain();
  }

  @override
  Stream<bool> watchIsFavorite(int key) {
    return hiveDataSource.watchContainsKey(key);
  }

  @override
  Future<void> saveUserLocal(int key, UserGithub user) async {
    await hiveDataSource.userGithubBox
        .put(key, UserGithubHiveModel.fromDomain(user));
  }

  @override
  Future<void> deleteUserLocal(int key) async {
    await hiveDataSource.userGithubBox.delete(key);
  }

  GithubUser _mapUserToDomain(User dto) => GithubUser(
        id: dto.id ?? 0,
        login: dto.login ?? '',
        avatarUrl: dto.avatarUrl ?? '',
        htmlUrl: dto.htmlUrl ?? dto.url ?? '',
      );

  GithubUserDetail _mapDetailToDomain(UserDetail dto) => GithubUserDetail(
        id: dto.id ?? 0,
        login: dto.login ?? '',
        avatarUrl: dto.avatarUrl ?? '',
        htmlUrl: dto.htmlUrl ?? dto.url ?? '',
        name: _cleanNullable(dto.name),
        bio: _cleanNullable(dto.bio),
        company: _cleanNullable(dto.company),
        location: _cleanNullable(dto.location),
        blog: _cleanNullable(dto.blog),
        email: _cleanNullable(dto.email),
        twitterUsername: _cleanNullable(dto.twitterUsername),
        type: _cleanNullable(dto.type),
        publicRepos: dto.publicRepos ?? 0,
        publicGists: dto.publicGists ?? 0,
        followers: dto.followers ?? 0,
        following: dto.following ?? 0,
        createdAt: _cleanNullable(dto.createdAt),
        updatedAt: _cleanNullable(dto.updatedAt),
      );

  String? _cleanNullable(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
