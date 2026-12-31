import '../core/result.dart';
import '../entities/github_user.dart';
import '../entities/github_user_detail.dart';
import '../entities/user_github.dart';
import '../repositories/github_repo.dart';

class GithubUseCases {
  static const String defaultQuery = 'followers:>10000';

  final GithubRepo githubRepo;
  GithubUseCases({required this.githubRepo});

  static String normalizeQuery(String rawQuery) {
    final trimmed = rawQuery.trim();
    return trimmed.isEmpty ? defaultQuery : trimmed;
  }

  Future<Result<GithubSearchPage>> searchUser({
    required String query,
    required int page,
    int pageSize = 10,
  }) {
    return githubRepo.searchUser(
      query: normalizeQuery(query),
      page: page,
      pageSize: pageSize,
    );
  }

  Future<Result<GithubUserDetail>> detailUser(String username) {
    return githubRepo.detailUser(username);
  }

  List<UserGithub> getAllUserLocal() => githubRepo.getAllUserLocal();

  Stream<List<UserGithub>> watchAllUserLocal() =>
      githubRepo.watchAllUserLocal();

  UserGithub? getUserLocal(int key) => githubRepo.getUserLocal(key);

  Stream<bool> watchIsFavorite(int key) => githubRepo.watchIsFavorite(key);

  Future<void> saveUserLocal(UserGithub user) {
    return githubRepo.saveUserLocal(user.id, user);
  }

  Future<bool> toggleFavorite(GithubUserDetail detail, bool isFavorite) async {
    if (isFavorite) {
      await githubRepo.deleteUserLocal(detail.id);
      return false;
    }
    await githubRepo.saveUserLocal(
      detail.id,
      UserGithub(
        id: detail.id,
        login: detail.login,
        avatarUrl: detail.avatarUrl,
        htmlUrl: detail.htmlUrl,
      ),
    );
    return true;
  }

  Future<void> deleteUserLocal(int key) => githubRepo.deleteUserLocal(key);
}
