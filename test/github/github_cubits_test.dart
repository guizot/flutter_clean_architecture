import 'dart:async';
import 'package:flutter_clean_architecture/domain/core/result.dart';
import 'package:flutter_clean_architecture/domain/entities/github_user.dart';
import 'package:flutter_clean_architecture/domain/entities/github_user_detail.dart';
import 'package:flutter_clean_architecture/domain/entities/user_github.dart';
import 'package:flutter_clean_architecture/domain/repositories/github_repo.dart';
import 'package:flutter_clean_architecture/domain/usecases/github_usecases.dart';
import 'package:flutter_clean_architecture/presentation/pages/github/cubit/github_cubit.dart';
import 'package:flutter_clean_architecture/presentation/pages/github/cubit/github_detail_cubit.dart';
import 'package:flutter_clean_architecture/presentation/pages/github/cubit/github_detail_state.dart';
import 'package:flutter_clean_architecture/presentation/pages/github/cubit/github_favorite_cubit.dart';
import 'package:flutter_clean_architecture/presentation/pages/github/cubit/github_favorite_state.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeGithubRepo implements GithubRepo {
  String? lastSearchQuery;
  Result<GithubSearchPage> searchResult = const Success(
    GithubSearchPage(items: [], totalCount: 0, incompleteResults: false),
  );
  Result<GithubUserDetail> detailResult = const Failure('Not configured');

  final Map<int, UserGithub> _store = {};
  final StreamController<List<UserGithub>> _allController =
      StreamController<List<UserGithub>>.broadcast();

  void _emitStore() {
    _allController.add(_store.values.toList(growable: false));
  }

  @override
  Future<Result<GithubSearchPage>> searchUser({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    lastSearchQuery = query;
    return searchResult;
  }

  @override
  Future<Result<GithubUserDetail>> detailUser(String username) async {
    return detailResult;
  }

  @override
  List<UserGithub> getAllUserLocal() => _store.values.toList(growable: false);

  @override
  Stream<List<UserGithub>> watchAllUserLocal() async* {
    yield getAllUserLocal();
    yield* _allController.stream;
  }

  @override
  UserGithub? getUserLocal(int key) => _store[key];

  @override
  Stream<bool> watchIsFavorite(int key) async* {
    yield _store.containsKey(key);
    yield* _allController.stream.map((_) => _store.containsKey(key));
  }

  @override
  Future<void> saveUserLocal(int key, UserGithub user) async {
    _store[key] = user;
    _emitStore();
  }

  @override
  Future<void> deleteUserLocal(int key) async {
    _store.remove(key);
    _emitStore();
  }

  Future<void> dispose() => _allController.close();
}

void main() {
  late FakeGithubRepo fakeRepo;
  late GithubUseCases useCases;

  const sampleDetail = GithubUserDetail(
    id: 1024025,
    login: 'torvalds',
    name: 'Linus Torvalds',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1024025',
    htmlUrl: 'https://github.com/torvalds',
    company: 'Linux Foundation',
    location: 'Portland, OR',
    followers: 200000,
    following: 0,
    publicRepos: 7,
    publicGists: 0,
    createdAt: '2011-09-03T15:26:22Z',
  );

  setUp(() {
    fakeRepo = FakeGithubRepo();
    useCases = GithubUseCases(githubRepo: fakeRepo);
  });

  tearDown(() async {
    await fakeRepo.dispose();
  });

  test('GithubUseCases normalizes blank search queries to default', () {
    expect(GithubUseCases.normalizeQuery(''), GithubUseCases.defaultQuery);
    expect(GithubUseCases.normalizeQuery('   '), GithubUseCases.defaultQuery);
    expect(GithubUseCases.normalizeQuery('  octocat '), 'octocat');
  });

  test('GithubCubit returns domain users and throws on failure', () async {
    fakeRepo.searchResult = const Success(
      GithubSearchPage(
        items: [
          GithubUser(
            id: 1,
            login: 'torvalds',
            avatarUrl: 'https://img/1',
            htmlUrl: 'https://github.com/torvalds',
          ),
        ],
        totalCount: 1,
        incompleteResults: false,
      ),
    );
    final cubit = GithubCubit(githubUseCases: useCases);
    addTearDown(cubit.close);

    final users = await cubit.searchUser(query: '', page: 1);
    expect(fakeRepo.lastSearchQuery, GithubUseCases.defaultQuery);
    expect(users.length, 1);
    expect(users.first.login, 'torvalds');

    fakeRepo.searchResult = const Failure('Rate limit exceeded');
    expect(
      () => cubit.searchUser(query: 'torvalds', page: 1),
      throwsA(isA<Exception>()),
    );
  });

  test('GithubDetailCubit loads detail and toggles favorite with feedback',
      () async {
    fakeRepo.detailResult = const Success(sampleDetail);
    final cubit = GithubDetailCubit(githubUseCases: useCases);
    addTearDown(cubit.close);

    await cubit.loadDetail('torvalds');
    expect(cubit.state, isA<GithubDetailLoaded>());
    final loaded = cubit.state as GithubDetailLoaded;
    expect(loaded.detail.displayName, 'Linus Torvalds');
    expect(loaded.isFavorite, isFalse);

    await cubit.toggleFavorite();
    final saved = cubit.state as GithubDetailLoaded;
    expect(saved.isFavorite, isTrue);
    expect(saved.feedbackMessage, contains('Added'));

    await cubit.toggleFavorite();
    final removed = cubit.state as GithubDetailLoaded;
    expect(removed.isFavorite, isFalse);
    expect(removed.feedbackMessage, contains('Removed'));
  });

  test('GithubFavoriteCubit reactively updates on delete and undo restore',
      () async {
    const fav = UserGithub(
      id: 1024025,
      login: 'torvalds',
      avatarUrl: 'https://img',
      htmlUrl: 'https://github.com/torvalds',
    );
    await fakeRepo.saveUserLocal(fav.id, fav);

    final cubit = GithubFavoriteCubit(githubUseCases: useCases);
    addTearDown(cubit.close);

    cubit.watchFavorites();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const GithubFavoriteLoaded([fav]));

    await cubit.deleteFavorite(fav);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const GithubFavoriteEmpty());

    await cubit.restoreFavorite(fav);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, const GithubFavoriteLoaded([fav]));
  });
}
