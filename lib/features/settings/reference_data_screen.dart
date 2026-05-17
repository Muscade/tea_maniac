import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/brand.dart';
import '../../models/tag.dart';
import '../../services/brand_service.dart';
import '../../services/tag_service.dart';
import 'reference_providers.dart';

class ReferenceDataScreen extends ConsumerWidget {
  const ReferenceDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Справочники'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Бренды'),
              Tab(text: 'Теги'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BrandsTab(ref: ref),
            _TagsTab(ref: ref),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Brands tab
// ---------------------------------------------------------------------------

class _BrandsTab extends ConsumerWidget {
  const _BrandsTab({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef innerRef) {
    final brandsAsync = innerRef.watch(brandsProvider);

    return Scaffold(
      body: brandsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (brands) => brands.isEmpty
            ? const Center(child: Text('Нет брендов'))
            : ListView.builder(
                itemCount: brands.length,
                itemBuilder: (context, i) {
                  final brand = brands[i];
                  return Dismissible(
                    key: ValueKey(brand.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      color: Colors.red,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) =>
                        _confirmDeleteBrand(context, innerRef, brand),
                    onDismissed: (_) {},
                    child: ListTile(
                      title: Text(brand.name),
                      subtitle: brand.country != null
                          ? Text(brand.country!)
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _showBrandDialog(context, innerRef, brand: brand),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () async {
                              final ok = await _confirmDeleteBrand(
                                  context, innerRef, brand);
                              if (!ok && context.mounted) {
                                // error already shown in _confirmDeleteBrand
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_brands',
        onPressed: () => _showBrandDialog(context, innerRef),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<bool> _confirmDeleteBrand(
    BuildContext context,
    WidgetRef ref,
    Brand brand,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить бренд?'),
        content: Text('Бренд "${brand.name}" будет удалён.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await ref.read(brandServiceProvider).delete(brand.id);
      return true;
    } on BrandInUseException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Используется в ${e.count} пакетиках — удаление невозможно',
            ),
          ),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
      return false;
    }
  }

  Future<void> _showBrandDialog(
    BuildContext context,
    WidgetRef ref, {
    Brand? brand,
  }) async {
    final nameCtrl = TextEditingController(text: brand?.name ?? '');
    final countryCtrl = TextEditingController(text: brand?.country ?? '');
    final websiteCtrl = TextEditingController(text: brand?.website ?? '');
    final notesCtrl = TextEditingController(text: brand?.notes ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(brand == null ? 'Добавить бренд' : 'Редактировать бренд'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Название'),
                autofocus: true,
              ),
              TextField(
                controller: countryCtrl,
                decoration: const InputDecoration(labelText: 'Страна'),
              ),
              TextField(
                controller: websiteCtrl,
                decoration: const InputDecoration(labelText: 'Сайт'),
              ),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(labelText: 'Примечания'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (saved != true || nameCtrl.text.trim().isEmpty) return;

    final updated = Brand(
      id: brand?.id ?? '',
      name: nameCtrl.text.trim(),
      country:
          countryCtrl.text.trim().isEmpty ? null : countryCtrl.text.trim(),
      website:
          websiteCtrl.text.trim().isEmpty ? null : websiteCtrl.text.trim(),
      notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
    );

    try {
      if (brand == null) {
        await ref.read(brandServiceProvider).add(updated);
      } else {
        await ref.read(brandServiceProvider).update(updated);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    }
  }
}

// ---------------------------------------------------------------------------
// Tags tab
// ---------------------------------------------------------------------------

class _TagsTab extends ConsumerWidget {
  const _TagsTab({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef innerRef) {
    final tagsAsync = innerRef.watch(tagsProvider);

    return Scaffold(
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (tags) => tags.isEmpty
            ? const Center(child: Text('Нет тегов'))
            : ListView.builder(
                itemCount: tags.length,
                itemBuilder: (context, i) {
                  final tag = tags[i];
                  return Dismissible(
                    key: ValueKey(tag.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      color: Colors.red,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) =>
                        _confirmDeleteTag(context, innerRef, tag),
                    onDismissed: (_) {},
                    child: ListTile(
                      leading: tag.colorHex != null
                          ? CircleAvatar(
                              radius: 12,
                              backgroundColor: _parseColor(tag.colorHex!),
                            )
                          : const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.grey,
                            ),
                      title: Text(tag.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () =>
                                _showTagDialog(context, innerRef, tag: tag),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.red),
                            onPressed: () =>
                                _confirmDeleteTag(context, innerRef, tag),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_tags',
        onPressed: () => _showTagDialog(context, innerRef),
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      final cleaned = hex.replaceAll('#', '');
      return Color(int.parse('FF$cleaned', radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }

  Future<bool> _confirmDeleteTag(
    BuildContext context,
    WidgetRef ref,
    Tag tag,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить тег?'),
        content: Text('Тег "${tag.name}" будет удалён.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await ref.read(tagServiceProvider).delete(tag.id);
      return true;
    } on TagInUseException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Используется в ${e.count} пакетиках — удаление невозможно',
            ),
          ),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
      return false;
    }
  }

  Future<void> _showTagDialog(
    BuildContext context,
    WidgetRef ref, {
    Tag? tag,
  }) async {
    final nameCtrl = TextEditingController(text: tag?.name ?? '');
    final colorCtrl = TextEditingController(text: tag?.colorHex ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tag == null ? 'Добавить тег' : 'Редактировать тег'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Название'),
              autofocus: true,
            ),
            TextField(
              controller: colorCtrl,
              decoration: const InputDecoration(
                labelText: 'Цвет (hex, напр. #4CAF50)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (saved != true || nameCtrl.text.trim().isEmpty) return;

    final updated = Tag(
      id: tag?.id ?? '',
      name: nameCtrl.text.trim(),
      colorHex:
          colorCtrl.text.trim().isEmpty ? null : colorCtrl.text.trim(),
    );

    try {
      if (tag == null) {
        await ref.read(tagServiceProvider).add(updated);
      } else {
        await ref.read(tagServiceProvider).update(updated);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка: $e')));
      }
    }
  }
}
