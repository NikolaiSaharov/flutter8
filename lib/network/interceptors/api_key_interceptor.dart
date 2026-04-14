import 'package:dio/dio.dart';

import '../token_provider.dart';

class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor(this._tokenProvider);

  final TokenProvider _tokenProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final apiKey = _tokenProvider.apiKey.trim();
    if (apiKey.isNotEmpty) {
      options.headers['X-Api-Key'] = apiKey;
    }
    super.onRequest(options, handler);
  }
}
