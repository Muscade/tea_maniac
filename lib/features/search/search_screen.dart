import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/tea_bag.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/tea_bag_card.dart';
import '../collection/collection_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<TeaBag>? _results;
  bool _loading = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _search(query.trim());
    });
  }

  Future<void> _search(String query) async {
    if (query == _lastQuery) return;
    _lastQuery = query;

    if (query.isEmpty) {
      setState(() {
        _results = null;
        _loading = false;
      });
      return;
    }

    setState(() => _loading = true);

    final service = ref.read(teaBagServiceProvider);
    final results = await service.searchByTokens(query);
    if (mounted && _lastQuery == query) {
      setState(() {
        _results = results;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Поиск по коллекции…',
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_results == null) {
      return const EmptyState(
        icon: Icons.search,
        title: 'Начните вводить запрос',
        subtitle: 'Поиск по названию, бренду, стране и тегам',
      );
    }

    if (_results!.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'Ничего не найдено',
        subtitle: 'Попробуйте другой запрос',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _results!.length,
      itemBuilder: (context, index) {
        final tea = _results![index];
        return SizedBox(
          height: 120,
          child: TeaBagCard(
            teaBag: tea,
            onTap: () => context.push('/detail/${tea.id}'),
          ),
        );
      },
    );
  }
}
