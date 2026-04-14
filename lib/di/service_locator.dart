import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../network/interceptors/api_key_interceptor.dart';
import '../network/token_provider.dart';
import '../services/quotes_service.dart';

final serviceLocator = GetIt.instance;
const _baseUrl = 'https://api.api-ninjas.com/v2';
const _connectTimeout = Duration(seconds: 15);
const _receiveTimeout = Duration(seconds: 20);
const _sendTimeout = Duration(seconds: 15);

void setupServiceLocator() {
  if (serviceLocator.isRegistered<Dio>()) return;

  _registerTokenProvider();
  _registerDio();
  _registerQuotesService();
}

void _registerTokenProvider() {
  serviceLocator.registerLazySingleton<TokenProvider>(TokenProvider.new);
}

void _registerDio() {
  serviceLocator.registerLazySingleton<Dio>(_buildDio);
}

void _registerQuotesService() {
  serviceLocator.registerLazySingleton<QuotesService>(
    () => QuotesService(serviceLocator<Dio>()),
  );
}

Dio _buildDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _connectTimeout,
      receiveTimeout: _receiveTimeout,
      sendTimeout: _sendTimeout,
    ),
  );

  dio.interceptors.addAll([
    ApiKeyInterceptor(serviceLocator<TokenProvider>()),
    _buildPrettyLogger(),
  ]);

  return dio;
}

PrettyDioLogger _buildPrettyLogger() {
  return PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
  );
}
