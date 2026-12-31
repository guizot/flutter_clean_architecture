import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/core/result.dart';
import '../../../../domain/entities/github_user.dart';
import '../../../../domain/usecases/github_usecases.dart';
import 'github_state.dart';

class GithubCubit extends Cubit<GithubCubitState> {
  final GithubUseCases githubUseCases;

  GithubCubit({required this.githubUseCases}) : super(GithubInitial());

  Future<List<GithubUser>> searchUser({
    required String query,
    required int page,
    int pageSize = 10,
  }) async {
    final result = await githubUseCases.searchUser(
      query: query,
      page: page,
      pageSize: pageSize,
    );
    return switch (result) {
      Success(data: final searchPage) => searchPage.items,
      Failure(message: final message) => throw Exception(message),
    };
  }
}
