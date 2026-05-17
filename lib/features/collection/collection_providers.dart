import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/tea_bag.dart';
import '../../services/tea_bag_service.dart';
import '../auth/auth_providers.dart';

// ---------------------------------------------------------------------------
// Service instance
// ---------------------------------------------------------------------------

final teaBagServiceProvider = Provider<TeaBagService>((_) => TeaBagService());

// ---------------------------------------------------------------------------
// Raw collection stream (newest first from Firestore)
// ---------------------------------------------------------------------------

final collectionStreamProvider = StreamProvider<List<TeaBag>>((ref) {
  final user = ref.watch(currentUserProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(teaBagServiceProvider).getCollection();
});

// ---------------------------------------------------------------------------
// Sort order — 'newest' | 'name' | 'brand' | 'rating'
// ---------------------------------------------------------------------------

class SortOrderNotifier extends Notifier<String> {
  @override
  String build() => 'newest';

  void set(String order) => state = order;
}

final sortOrderProvider =
    NotifierProvider<SortOrderNotifier, String>(SortOrderNotifier.new);

// ---------------------------------------------------------------------------
// Filter state
// ---------------------------------------------------------------------------

class FilterState {
  const FilterState({
    this.teaTypes = const {},
    this.minRating,
  });

  final Set<TeaType> teaTypes;
  final int? minRating; // 1–5 or null (no filter)

  bool get isActive => teaTypes.isNotEmpty || minRating != null;

  FilterState copyWith({
    Set<TeaType>? teaTypes,
    int? minRating,
    bool clearMinRating = false,
  }) =>
      FilterState(
        teaTypes: teaTypes ?? this.teaTypes,
        minRating: clearMinRating ? null : (minRating ?? this.minRating),
      );
}

class FilterNotifier extends Notifier<FilterState> {
  @override
  FilterState build() => const FilterState();

  void setTeaTypes(Set<TeaType> types) =>
      state = state.copyWith(teaTypes: types);

  void setMinRating(int? rating) =>
      state = state.copyWith(minRating: rating, clearMinRating: rating == null);

  void reset() => state = const FilterState();
}

final filterProvider =
    NotifierProvider<FilterNotifier, FilterState>(FilterNotifier.new);

// ---------------------------------------------------------------------------
// Filtered + sorted collection (derived provider)
// ---------------------------------------------------------------------------

final filteredCollectionProvider = Provider<AsyncValue<List<TeaBag>>>((ref) {
  final raw = ref.watch(collectionStreamProvider);
  final sort = ref.watch(sortOrderProvider);
  final filter = ref.watch(filterProvider);

  return raw.whenData((items) {
    var list = items;

    // Apply type filter
    if (filter.teaTypes.isNotEmpty) {
      list = list.where((t) => filter.teaTypes.contains(t.teaType)).toList();
    }

    // Apply min rating filter (packaging rating)
    if (filter.minRating != null) {
      list = list
          .where((t) =>
              t.ratings.packaging != null &&
              t.ratings.packaging! >= filter.minRating!)
          .toList();
    }

    // Apply sort
    final sorted = List<TeaBag>.from(list);
    switch (sort) {
      case 'name':
        sorted.sort((a, b) => a.name.compareTo(b.name));
      case 'brand':
        sorted.sort((a, b) {
          final brandCmp = a.brand.compareTo(b.brand);
          return brandCmp != 0 ? brandCmp : a.name.compareTo(b.name);
        });
      case 'rating':
        sorted.sort((a, b) {
          final aR = a.ratings.packaging ?? 0;
          final bR = b.ratings.packaging ?? 0;
          return bR.compareTo(aR); // descending
        });
      default: // 'newest' — already ordered by Firestore
        break;
    }

    return sorted;
  });
});
