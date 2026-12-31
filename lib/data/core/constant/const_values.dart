class ConstValues {

  static const String token = 'token';

  /// TMDB REMOTE SOURCE
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3/';
  static const String tmdbImageUrl = 'https://image.tmdb.org/t/p';
  static const String tmdbToken = String.fromEnvironment('TMDB_TOKEN');

  /// GITHUB REMOTE SOURCE
  static const String githubBaseUrl = 'https://api.github.com/';
  static const String githubToken = String.fromEnvironment('GITHUB_TOKEN');

  /// GRAPHQL REMOTE SOURCE
  static const String graphQLBaseUrl = 'http://10.0.2.2:1337/graphql';
  static const String graphQLTokenKey = 'graph_ql_token_key';

  /// HIVE LOCAL SOURCE
  static const String userGithubBox = "userGithubBox";

  /// SQLITE LOCAL SOURCE
  static const String moviesTable = "movies";

}