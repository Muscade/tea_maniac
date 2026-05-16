import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
// Placeholder screens — replaced phase-by-phase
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
// Router
// ---------------------------------------------------------------------------
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.collection,
  routes: [
    GoRoute(
      path: AppRoutes.collection,
      builder: (_, __) => const _Placeholder('CollectionScreen'),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (_, __) => const _Placeholder('SignInScreen'),
    ),
    GoRoute(
      path: AppRoutes.detail,
      builder: (context, state) =>
          _Placeholder('DetailScreen — id: ${state.pathParameters['id']}'),
    ),
    GoRoute(
      path: AppRoutes.add,
      builder: (_, __) => const _Placeholder('AddEditScreen (add)'),
    ),
    GoRoute(
      path: AppRoutes.edit,
      builder: (context, state) =>
          _Placeholder('AddEditScreen (edit) — id: ${state.pathParameters['id']}'),
    ),
    GoRoute(
      path: AppRoutes.search,
      builder: (_, __) => const _Placeholder('SearchScreen'),
    ),
    GoRoute(
      path: AppRoutes.trade,
      builder: (context, state) =>
          _Placeholder('TradeProposalScreen — teaBagId: ${state.pathParameters['teaBagId']}'),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (_, __) => const _Placeholder('SettingsScreen'),
    ),
    GoRoute(
      path: AppRoutes.photo,
      builder: (_, __) => const _Placeholder('FullscreenPhotoScreen'),
    ),
    GoRoute(
      path: AppRoutes.proposals,
      builder: (_, __) => const _Placeholder('ProposalsListScreen'),
    ),
  ],
);
