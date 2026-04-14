class Quote {
  Quote({
    required this.quote,
    required this.author,
    required this.work,
    required this.categories,
  });

  final String quote;
  final String author;
  final String work;
  final List<String> categories;

  factory Quote.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'];
    final categories = rawCategories is List
        ? rawCategories
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];

    return Quote(
      quote: (json['quote'] as String?)?.trim() ?? '',
      author: (json['author'] as String?)?.trim() ?? '',
      work: (json['work'] as String?)?.trim() ?? '',
      categories: categories,
    );
  }
}
