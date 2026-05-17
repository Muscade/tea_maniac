// T064 — Widget test for CollectionScreen (constitution Principle II).
//
// Verifies: grid renders N TeaBagCards; EmptyState renders on empty list;
// FAB visible for admin; FAB hidden for non-admin.
//
// No Firebase involved — all providers are overridden with in-memory fakes.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_maniac/features/auth/auth_providers.dart';
import 'package:tea_maniac/features/collection/collection_providers.dart';
import 'package:tea_maniac/features/collection/collection_screen.dart';
import 'package:tea_maniac/models/tea_bag.dart';
import 'package:tea_maniac/shared/widgets/empty_state.dart';
import 'package:tea_maniac/shared/widgets/tea_bag_card.dart';

// ---------------------------------------------------------------------------
// Fake data factory
// ---------------------------------------------------------------------------

TeaBag _fakeTea(String id, String name) => TeaBag(
      id: id,
      name: name,
      brand: 'TestBrand',
      teaType: TeaType.green,
      quantity: 1,
      tags: const [],
      searchTokens: const [],
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      createdBy: 'test',
      ratings: const TeaBagRatings(),
      acquisition: const TeaBagAcquisition(),
    );

// ---------------------------------------------------------------------------
// Test app builder — overrides are built internally to avoid typing List<Override>
// ---------------------------------------------------------------------------

Widget _buildApp({
  List<TeaBag> items = const [],
  bool isAdmin = false,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const CollectionScreen()),
      GoRoute(path: '/search', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/settings', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/add', builder: (_, _) => const SizedBox()),
      GoRoute(path: '/detail/:id', builder: (_, _) => const SizedBox()),
    ],
  );

  return ProviderScope(
    overrides: [
      filteredCollectionProvider.overrideWith((_) => AsyncData(items)),
      isAdminProvider.overrideWith((_) async => isAdmin),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('CollectionScreen', () {
    testWidgets('renders TeaBagCards for items in the collection',
        (tester) async {
      // GridView.builder is lazy — in an 800×600 test viewport with the
      // 2-column/0.72-aspect grid, only the first row (2 cards) is built.
      // Verify via: (a) at least 2 cards are rendered, (b) AppBar count is 3.
      final items = [
        _fakeTea('1', 'Darjeeling'),
        _fakeTea('2', 'Earl Grey'),
        _fakeTea('3', 'Peppermint'),
      ];

      await tester.pumpWidget(_buildApp(items: items));
      await tester.pump();

      // At least first-row cards are built
      expect(find.byType(TeaBagCard), findsAtLeastNWidgets(2));
      // Title confirms all 3 items are in the provider data
      expect(find.text('Коллекция (3)'), findsOneWidget);
      // First-row card text is visible
      expect(find.text('Darjeeling'), findsOneWidget);
      expect(find.text('Earl Grey'), findsOneWidget);
    });

    testWidgets('renders EmptyState when collection is empty', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.byType(TeaBagCard), findsNothing);
    });

    testWidgets('FAB is visible for admin', (tester) async {
      await tester.pumpWidget(_buildApp(isAdmin: true));
      await tester.pump(); // resolve isAdminProvider future

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('FAB is hidden for non-admin viewer', (tester) async {
      await tester.pumpWidget(_buildApp(isAdmin: false));
      await tester.pump();

      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('AppBar shows item count', (tester) async {
      final items = [_fakeTea('a', 'Oolong'), _fakeTea('b', 'Sencha')];

      await tester.pumpWidget(_buildApp(items: items));
      await tester.pump();

      expect(find.text('Коллекция (2)'), findsOneWidget);
    });
  });
}
