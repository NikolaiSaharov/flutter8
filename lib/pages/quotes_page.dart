import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../di/service_locator.dart';
import '../models/quote.dart';
import '../services/quotes_service.dart';

class QuotesPage extends StatefulWidget {
  const QuotesPage({super.key});

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  final _service = serviceLocator<QuotesService>();
  final _categoryController = TextEditingController(text: 'happiness');
  final _excludeController = TextEditingController();
  final _authorController = TextEditingController();
  final _workController = TextEditingController();

  final List<Quote> _quotes = [];
  final Set<String> _favorites = {};
  bool _loading = false;
  String? _error;
  int _count = 3;
  bool _showFilters = false;

  @override
  void dispose() {
    _categoryController.dispose();
    _excludeController.dispose();
    _authorController.dispose();
    _workController.dispose();
    super.dispose();
  }

  Future<void> _load({required bool append}) async {
    final categories = _categoryController.text.trim();
    final exclude = _excludeController.text.trim();
    final author = _authorController.text.trim();
    final work = _workController.text.trim();

    setState(() {
      _loading = true;
      _error = null;
      if (!append) _quotes.clear();
    });

    try {
      final items = await _service.fetchQuotes(
        categoriesCsv: categories,
        excludeCategoriesCsv: exclude,
        author: author,
        work: work,
        count: _count,
      );
      setState(() {
        final existing = _quotes.map((e) => e.quote).toSet();
        for (final q in items) {
          if (existing.add(q.quote)) _quotes.add(q);
        }
      });
    } on DioException catch (e) {
      setState(() {
        final status = e.response?.statusCode;
        final apiMsg = (e.response?.data is Map)
            ? (e.response?.data as Map)['error']?.toString()
            : null;
        _error = [
          'Ошибка сети${status != null ? ' ($status)' : ''}',
          if (apiMsg != null && apiMsg.isNotEmpty) apiMsg,
          if (e.message != null && e.message!.isNotEmpty) e.message!,
        ].join('\n');
      });
    } catch (e) {
      setState(() => _error = 'Ошибка: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _clear() {
    setState(() {
      _quotes.clear();
      _error = null;
    });
  }

  void _toggleFavorite(Quote q) {
    setState(() {
      if (_favorites.contains(q.quote)) {
        _favorites.remove(q.quote);
      } else {
        _favorites.add(q.quote);
      }
    });
  }

  void _removeQuote(Quote q) {
    setState(() {
      _quotes.removeWhere((e) => e.quote == q.quote);
      _favorites.remove(q.quote);
    });
  }

  @override
  Widget build(BuildContext context) {
    final canInteract = !_loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Ninjas • Quotes'),
        actions: [
          IconButton(
            tooltip: _showFilters ? 'Скрыть фильтры' : 'Показать фильтры',
            onPressed: canInteract
                ? () => setState(() => _showFilters = !_showFilters)
                : null,
            icon: Icon(_showFilters ? Icons.tune : Icons.tune_outlined),
          ),
          IconButton(
            tooltip: 'Очистить',
            onPressed: canInteract && _quotes.isNotEmpty ? _clear : null,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(append: false),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _categoryController,
              enabled: canInteract,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(append: false),
              decoration: const InputDecoration(
                labelText: 'Категории (один endpoint: /randomquotes)',
                hintText: 'happiness,success,love (можно пусто)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_showFilters) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _excludeController,
                enabled: canInteract,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Исключить категории (exclude_categories)',
                  hintText: 'love,philosophy',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _authorController,
                enabled: canInteract,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Автор (author)',
                  hintText: 'Einstein',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _workController,
                enabled: canInteract,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Произведение (work)',
                  hintText: 'War',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canInteract ? () => _load(append: false) : null,
                    icon: const Icon(Icons.download),
                    label: const Text('Загрузить'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: canInteract ? () => _load(append: true) : null,
                    icon: const Icon(Icons.add),
                    label: const Text('Ещё'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Сколько цитат за раз: $_count',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: Slider(
                    value: _count.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$_count',
                    onChanged: canInteract
                        ? (v) => setState(() => _count = v.round())
                        : null,
                  ),
                ),
              ],
            ),
            if (_loading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              MaterialBanner(
                content: Text(_error!),
                actions: [
                  TextButton(
                    onPressed: () => setState(() => _error = null),
                    child: const Text('ОК'),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (_quotes.isEmpty && !_loading)
              const Text('Нажми «Загрузить» или потяни вниз для обновления.'),
            ..._quotes.map(
              (q) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.quote,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (q.author.isNotEmpty) Chip(label: Text(q.author)),
                          if (q.work.isNotEmpty) Chip(label: Text(q.work)),
                          for (final c in q.categories.take(3))
                            Chip(label: Text(c)),
                          IconButton(
                            tooltip: _favorites.contains(q.quote)
                                ? 'Убрать из избранного'
                                : 'В избранное',
                            onPressed: () => _toggleFavorite(q),
                            icon: Icon(
                              _favorites.contains(q.quote)
                                  ? Icons.star
                                  : Icons.star_border,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Удалить',
                            onPressed: () => _removeQuote(q),
                            icon: const Icon(Icons.close),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: q.quote),
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Скопировано')),
                              );
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Копировать'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
