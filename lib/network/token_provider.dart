class TokenProvider {
  String get apiKey => const String.fromEnvironment(
        'API_NINJAS_KEY',
        defaultValue: 'dstJYuIvwMh3DkLAGPLz3FTsA4RwUAfAzbHAAT9R',
      );
}
