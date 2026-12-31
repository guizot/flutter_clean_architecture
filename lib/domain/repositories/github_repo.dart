import '../core/result.dart';
import '../entities/github_user.dart';
import '../entities/github_user_detail.dart';
import '../entities/user_github.dart';

abstract class GithubRepo {
  Future<Result<GithubSearchPage>> searchUser({
    required String query,
    required int page,
    required int pageSize,
  });

  Future<Result<GithubUserDetail>> detailUser(String username);

  List<UserGithub> getAllUserLocal();
  Stream<List<UserGithub>> watchAllUserLocal();
  UserGithub? getUserLocal(int key);
  Stream<bool> watchIsFavorite(int key);
  Future<void> saveUserLocal(int key, UserGithub user);
  Future<void> deleteUserLocal(int key);
}
