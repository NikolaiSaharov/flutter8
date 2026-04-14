import 'package:dio/dio.dart';

import '../models/quote.dart';

class QuotesService {
  QuotesService(this._dio);

  final Dio _dio;

  Future<List<Quote>> fetchQuotes({
    required String categoriesCsv,
    String? excludeCategoriesCsv,
    String? author,
    String? work,
    int count = 1,
  }) async {
    final safeCount = count.clamp(1, 10);
    final trimmedCategories = categoriesCsv.trim();
    final trimmedExclude = (excludeCategoriesCsv ?? '').trim();
    final trimmedAuthor = (author ?? '').trim();
    final trimmedWork = (work ?? '').trim();

    final List<Quote> result = [];
    for (var i = 0; i < safeCount; i++) {
      final qp = <String, dynamic>{};
      if (trimmedCategories.isNotEmpty) qp['categories'] = trimmedCategories;
      if (trimmedExclude.isNotEmpty) qp['exclude_categories'] = trimmedExclude;
      if (trimmedAuthor.isNotEmpty) qp['author'] = trimmedAuthor;
      if (trimmedWork.isNotEmpty) qp['work'] = trimmedWork;

      final response = await _dio.get(
        '/randomquotes',
        queryParameters: qp.isEmpty ? null : qp,
      );

      final data = response.data;
      if (data is! List) continue;

      final quotes = data
          .whereType<Map>()
          .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
          .where((q) => q.quote.isNotEmpty)
          .toList(growable: false);

      result.addAll(quotes);
    }

    return result;
  }
}
