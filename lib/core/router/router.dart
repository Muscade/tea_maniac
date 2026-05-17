import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/add_edit/add_edit_screen.dart';
import '../../features/collection/collection_providers.dart';
import '../../features/collection/collection_screen.dart';
import '../../features/detail/detail_screen.dart';
import '../../features/search/search_screen.dart';

// ---------------------------------------------------------------------------
// Named route paths
// ---------------------------------------------------------------------------
class AppRoutes {
  static const collection = '/';
  static const signIn = '/signin';
  static const detail = '/detail/:id';
  static const add = '/add';
  static const edit = '/edit/:id';
  static const search = '/search';
  static const trade = '/trade/:teaBagId';
  static const settings = '/settings';
  static const photo = '/photo';
  static const proposals = '/proposals';
}

// ---------------------------------------------------------------------------
// Placeholder — for screens not yet implemented
// ---------------------------------------------------------------------------
class _Placeholder extends StatelessWidget {
  const _Placeholder(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(label)),
        body: Center(child: Text(label)),
      );
}

// ---------------------------------------------------------------------------
// Edit screen loader — fetches TeaBag by ID then renders AddEditScreen
// ---------------------------------------------------------------------------
class _EditScreenLoader extends ConsumerWidget {
  const _EditScreenLoader({required this.teaBagId});
  final String teaBagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teaBagAsync = ref.watch(
      FutureProvider.autoDispose((r) =>
          r.read(teaBagServiceProvider).getById(teaBagId)).future,
    );
    return FutureBuilder(
      future: teaBagAsync,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
        }
        if (snap.data == null) {
          return Scaffold(appBar: AppBar(title: const Text('Не найдено')));
        }
        return AddEditScreen(initial: snap.data);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Router
// ---------------------------------------------------------------------------
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.collection,
  routes: [
    GoRoute(
      path: AppRoutes.collection,
      builder: (_, _) => const CollectionScreen(),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (_, _) => const _Placeholder('SignInScreen'),
    ),
    GoRoute(
      path: AppRoutes.detail,
      builder: (_, state) =>
          DetailScreen(teaBagId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.add,
      builder: (_, _) => const AddEditScreen(),
    ),
    GoRoute(
      path: AppRoutes.edit,
      // initial TeaBag loaded inside AddEditScreen via teaBagId
      builder: (_, state) =>
          _EditScreenLoader(teaBagId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (_, _) => const SearchScreen(),
    ),
    GoRoute(
      path: AppRoutes.trade,
      builder: (_, state) =>
          _Placeholder('TradeProposalScreen — ${state.pathParameters['teaBagId']}'),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (_, _) => const _Placeholder('SettingsScreen'),
    ),
    GoRoute(
      path: AppRoutes.photo,
      builder: (_, _) => const _Placeholder('FullscreenPhotoScreen'),
    ),
    GoRoute(
      path: AppRoutes.proposals,
      builder: (_, _) => const _Placeholder('ProposalsListScreen'),
    ),
  ],
);
