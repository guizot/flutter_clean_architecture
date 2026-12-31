import 'package:dio/dio.dart';
import '../constant/const_values.dart';
import 'package:flutter_clean_architecture/data/data_source/shared/shared_preferences_data_source.dart';

class GithubInterceptor extends Interceptor {

  final SharedPreferenceDataSource sharedPreferenceDataSource;
  GithubInterceptor({required this.sharedPreferenceDataSource});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.receiveTimeout = const Duration(seconds: 10);
    options.connectTimeout = const Duration(seconds: 10);
    options.contentType = 'application/json';
    options.headers['Accept'] = 'application/vnd.github+json';
    if (ConstValues.githubToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${ConstValues.githubToken}';
    }
    return super.onRequest(options, handler);
  }

}