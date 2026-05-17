import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/add_edit/add_edit_screen.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/collection/collection_providers.dart';
import '../../features/collection/collection_screen.dart';
import '../../features/detail/detail_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/user_management_screen.dart';
import '../../features/settings/reference_data_screen.dart';
import '../../features/trade/proposals_list_screen.dart';
import '../../features/trade/trade_proposal_screen.dart';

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
  static const userManagement = '/settings/users';
  static const referenceData = '/settings/reference';
}

// ---------------------------------------------------------------------------
// Edit screen loader — fetches TeaBag by ID then renders AddEditScreen
// ---------------------------------------------------------------------------
class _EditScreenLoader extends ConsumerWidget {
  const _EditScreenLoader({required this.teaBagId});
  final String teaBagId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teaBagFuture = ref.watch(
      FutureProvider.autoDispose(
        (r) => r.read(teaBagServiceProvider).getById(teaBagId),
      ).future,
    );
    return FutureBuilder(
      future: teaBagFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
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
// Router with auth redirect
// ---------------------------------------------------------------------------

// ChangeNotifier that triggers GoRouter to re-evaluate redirect on auth changes.
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(ProviderContainer container) {
    _sub = container.listen<AsyncValue<User?>>(
      currentUserProvider,
      (_, _) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<User?>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

GoRouter buildRouter(ProviderContainer container) {
  return GoRouter(
    initialLocation: AppRoutes.collection,
    refreshListenable: _AuthListenable(container),
    redirect: (context, state) {
      final authState = container.read(currentUserProvider);

      // Auth still loading — don't redirect yet.
      if (authState.isLoading) return null;

      final isSignedIn = authState.value != null;
      final isSignInRoute = state.matchedLocation == AppRoutes.signIn;

      if (!isSignedIn && !isSignInRoute) return AppRoutes.signIn;
      if (isSignedIn && isSignInRoute) return AppRoutes.collection;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.collection,
        builder: (_, _) => const CollectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, _) => const SignInScreen(),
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
            TradeProposalScreen(teaBagId: state.pathParameters['teaBagId']!),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.photo,
        builder: (_, _) => const Scaffold(body: Center(child: Text('Photo'))),
      ),
      GoRoute(
        path: AppRoutes.proposals,
        builder: (_, _) => const ProposalsListScreen(),
      ),
      GoRoute(
        path: AppRoutes.userManagement,
        builder: (_, _) => const UserManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.referenceData,
        builder: (_, _) => const ReferenceDataScreen(),
      ),
    ],
  );
}

// Lazy singleton — initialized in app.dart with ProviderContainer
late final GoRouter appRouter;
