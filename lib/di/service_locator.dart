import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../network/interceptors/api_key_interceptor.dart';
import '../network/token_provider.dart';
import '../services/quotes_service.dart';

final serviceLocator = GetIt.instance;

void setupServiceLocator() {
  if (serviceLocator.isRegistered<Dio>()) return;

  serviceLocator.registerLazySingleton<TokenProvider>(TokenProvider.new);

  serviceLocator.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.api-ninjas.com/v2',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 15),
      ),
    );

    dio.interceptors.addAll([
      ApiKeyInterceptor(serviceLocator<TokenProvider>()),
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    ]);

    return dio;
  });

  serviceLocator.registerLazySingleton<QuotesService>(
    () => QuotesService(serviceLocator<Dio>()),
  );
}
