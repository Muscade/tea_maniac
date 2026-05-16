import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';

import '../../core/router/router.dart';
import '../../models/tea_bag.dart';
import '../../shared/widgets/rating_stars.dart';
import '../../shared/widgets/tag_chip.dart';

// Provider to fetch a single tea bag by ID
final _teaBagByIdProvider =
    FutureProvider.family<TeaBag?, String>((ref, id) async {
  // Loaded from the collection stream cache for offline support
  // Full implementation in TeaBagService.getById() added in Phase 3
  return null; // placeholder — wired after TeaBagService.getById() exists
});

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.teaBagId});

  final String teaBagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teaBagAsync = ref.watch(_teaBagByIdProvider(teaBagId));

    return teaBagAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Ошибка: $e')),
      ),
      data: (tea) {
        if (tea == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Не найдено')),
            body: const Center(child: Text('Пакетик не найден')),
          );
        }
        return _DetailView(tea: tea);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.tea});
  final TeaBag tea;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tea.name),
        actions: [
          // Admin-only: shown after auth check is wired in Phase 6
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Редактировать',
            onPressed: () => context.push('/edit/${tea.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Удалить',
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroPhoto(context),
            const SizedBox(height: 16),
            _buildMetaSection(context),
          ],
        ),
      ),
      bottomNavigationBar: _TradeBar(tea: tea),
    );
  }

  Widget _buildHeroPhoto(BuildContext context) {
    if (tea.imageUrl == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => _openFullscreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CachedNetworkImage(
          imageUrl: tea.imageUrl!,
          height: 240,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  void _openFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
          ),
          body: PhotoView(
            imageProvider: CachedNetworkImageProvider(tea.imageUrl!),
            minScale: PhotoViewComputedScale.contained,
          ),
        ),
      ),
    );
  }

  Widget _buildMetaSection(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row(theme, 'Бренд', tea.brand),
        _row(theme, 'Тип', tea.teaType.name),
        if (tea.variety != null) _row(theme, 'Сорт', tea.variety!),
        if (tea.country != null) _row(theme, 'Страна', tea.country!),
        _row(theme, 'Количество', '${tea.quantity} шт.'),
        if (tea.acquisition.source != null)
          _row(theme, 'Источник', tea.acquisition.source!),
        if (tea.ratings.packaging != null || tea.ratings.taste != null) ...[
          const SizedBox(height: 8),
          Text('Упаковка', style: theme.textTheme.labelMedium),
          RatingStars(value: tea.ratings.packaging),
          Text('Вкус', style: theme.textTheme.labelMedium),
          RatingStars(value: tea.ratings.taste),
        ],
        if (tea.tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: tea.tags.map((t) => TagChip(label: t)).toList(),
          ),
        ],
        if (tea.notes != null && tea.notes!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Заметки', style: theme.textTheme.labelMedium),
          Text(tea.notes!, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }

  Widget _row(ThemeData theme, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(label, style: theme.textTheme.labelMedium),
            ),
            Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );

  Future<void> _confirmDelete(BuildContext context) async {
    // Wired to TeaBagService.delete() in T043
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить пакетик?'),
        content: Text('«${tea.name}» будет удалён навсегда.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Отмена'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}

class _TradeBar extends StatelessWidget {
  const _TradeBar({required this.tea});
  final TeaBag tea;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FilledButton.tonal(
          onPressed: () =>
              context.push(AppRoutes.trade.replaceAll(':teaBagId', tea.id)),
          child: const Text('Предложить обмен'),
        ),
      ),
    );
  }
}
