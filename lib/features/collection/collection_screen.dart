import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/router.dart';
import '../../features/auth/auth_providers.dart';
import '../../services/user_service.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/tea_bag_card.dart';
import 'collection_providers.dart';
import 'filter_sheet.dart';

class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collectionAsync = ref.watch(filteredCollectionProvider);
    final filter = ref.watch(filterProvider);
    final sortOrder = ref.watch(sortOrderProvider);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: collectionAsync.when(
          data: (items) => Text('Коллекция (${items.length})'),
          loading: () => const Text('Коллекция'),
          error: (_, _) => const Text('Коллекция'),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: filter.isActive,
              child: const Icon(Icons.filter_list),
            ),
            tooltip: 'Фильтр',
            onPressed: () => showFilterSheet(context),
          ),
          _SortButton(currentSort: sortOrder),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Поиск',
            onPressed: () => context.push(AppRoutes.search),
          ),
          if (isAdmin) _ProposalsBadgeButton(),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Настройки',
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: collectionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.local_cafe_outlined,
              title: filter.isActive
                  ? 'Ничего не найдено'
                  : 'Коллекция пуста',
              subtitle: filter.isActive
                  ? 'Попробуйте изменить фильтры'
                  : 'Добавьте первый пакетик!',
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.72,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final tea = items[index];
              return TeaBagCard(
                teaBag: tea,
                onTap: () => context.push('/detail/${tea.id}'),
              );
            },
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => context.push(AppRoutes.add),
              tooltip: 'Добавить',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _ProposalsBadgeButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadProposalCountProvider).value ?? 0;
    return IconButton(
      icon: Badge(
        label: Text('$count'),
        isLabelVisible: count > 0,
        child: const Icon(Icons.swap_horiz),
      ),
      tooltip: 'Предложения обмена',
      onPressed: () async {
        await context.push(AppRoutes.proposals);
        final user = ref.read(currentUserProvider).value;
        if (user != null) {
          await ref.read(userServiceProvider).resetUnreadProposals(user.uid);
        }
      },
    );
  }
}

class _SortButton extends ConsumerWidget {
  const _SortButton({required this.currentSort});
  final String currentSort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.sort),
      tooltip: 'Сортировка',
      onSelected: (value) =>
          ref.read(sortOrderProvider.notifier).set(value),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'newest', child: Text('Новые первыми')),
        PopupMenuItem(value: 'name', child: Text('По названию')),
        PopupMenuItem(value: 'brand', child: Text('По бренду')),
        PopupMenuItem(value: 'rating', child: Text('По рейтингу')),
      ],
    );
  }
}
