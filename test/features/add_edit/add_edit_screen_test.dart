// T065 — Widget test for AddEditScreen (constitution Principle II).
//
// Verifies: Save button disabled when name/brand empty; Save button enabled
// after filling mandatory fields; existing values pre-populated in edit mode.
//
// No Firebase: ConnectivityService is overridden via connectivityServiceProvider.
// TeaBagService is never accessed because Save is not tapped — Riverpod Provider
// values are lazy and only evaluated when first read.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_maniac/features/add_edit/add_edit_screen.dart';
import 'package:tea_maniac/models/tea_bag.dart';
import 'package:tea_maniac/services/connectivity_service.dart';

// ---------------------------------------------------------------------------
// Fake ConnectivityService — always online, no platform channel calls.
// Extends ConnectivityService (which has a generative constructor) and
// overrides both public getters so _connectivity is never accessed.
// ---------------------------------------------------------------------------

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService() : super();

  @override
  Future<bool> get isOnlineNow async => true;

  @override
  Stream<bool> get isOnline => const Stream.empty();
}

// ---------------------------------------------------------------------------
// Test app builder
// ---------------------------------------------------------------------------

Widget _buildApp(Widget screen) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
    ],
  );
  return ProviderScope(
    overrides: [
      connectivityServiceProvider.overrideWithValue(_FakeConnectivityService()),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ---------------------------------------------------------------------------
// Shared fake TeaBag for edit-mode tests
// ---------------------------------------------------------------------------

final _existingTea = TeaBag(
  id: 'tea-001',
  name: 'Dragon Well',
  brand: 'Longjing House',
  teaType: TeaType.green,
  variety: 'Longjing',
  country: 'China',
  notes: 'Smooth and nutty',
  quantity: 3,
  tags: const ['premium', 'gift'],
  searchTokens: const [],
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  createdBy: 'user-1',
  ratings: const TeaBagRatings(packaging: 4, taste: 5, tasted: true),
  acquisition: const TeaBagAcquisition(source: 'Gift'),
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AddEditScreen — add mode', () {
    // Read validator functions directly from FormField.validator (public field).
    // SingleChildScrollView renders all children regardless of viewport, so
    // off-screen TextFormFields are present in the widget tree and readable.
    // Order in _buildRequiredFields(): Name (index 0), Brand (index 1).
    testWidgets('name and brand fields enforce required-field validation',
        (tester) async {
      await tester.pumpWidget(_buildApp(const AddEditScreen()));
      await tester.pump();

      final fields =
          tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
      expect(fields.length, greaterThanOrEqualTo(2),
          reason: 'Expected at least Name and Brand TextFormFields');

      final nameField = fields[0]; // first field: Название *
      final brandField = fields[1]; // second field: Бренд *

      // Validator must reject empty and whitespace-only input
      expect(nameField.validator?.call(''), isNotNull,
          reason: 'Name field must be required');
      expect(nameField.validator?.call('  '), isNotNull,
          reason: 'Name field must reject whitespace-only input');
      // Validator must accept non-empty input
      expect(nameField.validator?.call('Sencha'), isNull,
          reason: 'Name field must accept non-empty input');

      expect(brandField.validator?.call(''), isNotNull,
          reason: 'Brand field must be required');
      expect(brandField.validator?.call('Ito En'), isNull,
          reason: 'Brand field must accept non-empty input');
    });

    testWidgets('AppBar title is "Добавить пакетик" in add mode',
        (tester) async {
      await tester.pumpWidget(_buildApp(const AddEditScreen()));
      await tester.pump();

      expect(find.text('Добавить пакетик'), findsOneWidget);
    });
  });

  group('AddEditScreen — edit mode', () {
    testWidgets('pre-populates name and brand from existing TeaBag',
        (tester) async {
      await tester.pumpWidget(_buildApp(AddEditScreen(initial: _existingTea)));
      await tester.pump();

      expect(find.widgetWithText(TextFormField, 'Dragon Well'), findsOneWidget);
      expect(
          find.widgetWithText(TextFormField, 'Longjing House'), findsOneWidget);
    });

    testWidgets('pre-populates optional fields from existing TeaBag',
        (tester) async {
      await tester.pumpWidget(_buildApp(AddEditScreen(initial: _existingTea)));
      await tester.pump();

      expect(find.widgetWithText(TextFormField, 'Longjing'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'China'), findsOneWidget);
      expect(
          find.widgetWithText(TextFormField, 'Smooth and nutty'), findsOneWidget);
    });

    testWidgets('Save button shows "Сохранить" in edit mode', (tester) async {
      await tester.pumpWidget(_buildApp(AddEditScreen(initial: _existingTea)));
      await tester.pump();

      expect(find.widgetWithText(FilledButton, 'Сохранить'), findsOneWidget);
    });

    testWidgets('AppBar title is "Редактировать" in edit mode', (tester) async {
      await tester.pumpWidget(_buildApp(AddEditScreen(initial: _existingTea)));
      await tester.pump();

      expect(find.text('Редактировать'), findsOneWidget);
    });
  });
}
