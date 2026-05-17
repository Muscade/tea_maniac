import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_view/photo_view.dart';

import '../../core/router/router.dart';
import '../../models/tea_bag.dart';
import '../../shared/widgets/rating_stars.dart';
import '../../shared/widgets/tag_chip.dart';
import '../auth/auth_providers.dart';
import '../collection/collection_providers.dart';

// Derives a single tea bag from the live collection stream so that edits
// are reflected immediately without invalidating a one-shot FutureProvider.
final teaBagByIdProvider =
    Provider.family<AsyncValue<TeaBag?>, String>((ref, id) {
  final collection = ref.watch(collectionStreamProvider);
  return collection.whenData((items) {
    for (final t in items) {
      if (t.id == id) return t;
    }
    return null;
  });
});

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.teaBagId});

  final String teaBagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teaBagAsync = ref.watch(teaBagByIdProvider(teaBagId));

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

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.tea});
  final TeaBag tea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final user = ref.watch(currentUserProvider).value;
    final isViewer = user != null && !isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(tea.name),
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Редактировать',
              onPressed: () => context.push('/edit/${tea.id}'),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Удалить',
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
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
      bottomNavigationBar: isViewer ? _TradeBar(tea: tea) : null,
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

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить пакетик?'),
        content: Text('«${tea.name}» будет удалён навсегда.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(teaBagServiceProvider).delete(tea.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пакетик удалён')),
        );
        context.go(AppRoutes.collection);
      }
    }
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
