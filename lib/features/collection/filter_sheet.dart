import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/tea_bag.dart';
import '../../shared/widgets/rating_stars.dart';
import 'collection_providers.dart';

void showFilterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _FilterSheetContent(),
  );
}

class _FilterSheetContent extends ConsumerStatefulWidget {
  const _FilterSheetContent();

  @override
  ConsumerState<_FilterSheetContent> createState() => _FilterSheetContentState();
}

class _FilterSheetContentState extends ConsumerState<_FilterSheetContent> {
  late Set<TeaType> _selectedTypes;
  late int? _minRating;

  @override
  void initState() {
    super.initState();
    final current = ref.read(filterProvider);
    _selectedTypes = Set.from(current.teaTypes);
    _minRating = current.minRating;
  }

  void _apply() {
    final notifier = ref.read(filterProvider.notifier);
    notifier.setTeaTypes(_selectedTypes);
    notifier.setMinRating(_minRating);
    Navigator.of(context).pop();
  }

  void _reset() {
    setState(() {
      _selectedTypes = {};
      _minRating = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Фильтры', style: theme.textTheme.titleLarge),
              TextButton(onPressed: _reset, child: const Text('Сбросить')),
            ],
          ),
          const SizedBox(height: 12),
          Text('Тип чая', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: TeaType.values.map((type) {
              final selected = _selectedTypes.contains(type);
              return FilterChip(
                label: Text(type.name),
                selected: selected,
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedTypes.add(type);
                    } else {
                      _selectedTypes.remove(type);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Минимальный рейтинг', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          RatingStars(
            value: _minRating,
            interactive: true,
            onChanged: (v) => setState(() => _minRating = v),
            size: 32,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _apply,
              child: const Text('Применить'),
            ),
          ),
        ],
      ),
    );
  }
}
