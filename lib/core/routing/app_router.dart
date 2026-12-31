import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/duas/presentation/screens/audio_screen.dart';
import '../../features/duas/presentation/screens/categories_screen.dart';
import '../../features/duas/presentation/screens/discover_screen.dart';
import '../../features/duas/presentation/screens/home_screen.dart';
import '../../features/duas/presentation/screens/main_shell_screen.dart';
import '../../features/duas/presentation/screens/onboarding_screen.dart';
import '../../features/duas/presentation/screens/profile_screen.dart';
import '../../features/duas/presentation/screens/reading_screen.dart';
import '../../features/duas/presentation/screens/saved_screen.dart';
import '../../features/duas/presentation/screens/search_screen.dart';
import '../../features/duas/presentation/screens/share_screen.dart';
import '../../features/duas/presentation/screens/splash_screen.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Provides the centralized [GoRouter] instance for the application.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splashPath,
    routes: [
      GoRoute(
        path: AppRoutes.splashPath,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingPath,
        name: AppRoutes.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homePath,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.discoverPath,
                name: AppRoutes.discoverName,
                builder: (context, state) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.savedPath,
                name: AppRoutes.savedName,
                builder: (context, state) => const SavedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profilePath,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.searchPath,
        name: AppRoutes.searchName,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.categoriesPath,
        name: AppRoutes.categoriesName,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.readingPath,
        name: AppRoutes.readingName,
        builder: (context, state) => ReadingScreen(
          duaId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.audioPath,
        name: AppRoutes.audioName,
        builder: (context, state) => AudioScreen(
          duaId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.sharePath,
        name: AppRoutes.shareName,
        builder: (context, state) => ShareScreen(
          duaId: state.pathParameters['id'] ?? '',
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
