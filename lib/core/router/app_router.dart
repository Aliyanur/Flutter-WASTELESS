import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/auth_page.dart';
import '../../features/challenges/presentation/challenges_page.dart';
import '../../features/eco_impact/presentation/impact_page.dart';
import '../../features/history/presentation/history_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/map/presentation/map_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/profile/presentation/profile_detail_pages.dart';
import '../../features/recycling/presentation/guide_page.dart';
import '../../features/reuse_ideas/presentation/ideas_page.dart';
import '../../features/scanner/presentation/scanner_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/waste_result/presentation/result_page.dart';
import '../widgets/app_shell.dart';

/// Собирает маршруты экранов и общую нижнюю панель приложения.
abstract final class AppRouter {
  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      GoRoute(path: '/auth', builder: (_, _) => const AuthPage()),
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const HomePage()),
          GoRoute(path: '/scanner', builder: (_, _) => const ScannerPage()),
          GoRoute(
            path: '/ideas',
            builder: (_, state) => IdeasPage(
              initialCategory: state.extra as String?,
              initialCompleted:
                  state.uri.queryParameters['completed'] == 'true',
              initialFavoritesOnly:
                  state.uri.queryParameters['favorites'] == 'true',
            ),
          ),
          GoRoute(
            path: '/challenges',
            builder: (_, _) => const ChallengesPage(),
          ),
          GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
          GoRoute(
            path: '/profile/edit',
            builder: (_, _) => const EditProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/result',
        builder: (_, state) => ResultPage(draft: state.extra as ScanDraft),
      ),
      GoRoute(
        path: '/ideas/:id',
        builder: (_, state) => IdeaDetailPage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/profile/saved-ideas',
        builder: (_, _) => const SavedIdeasPage(),
      ),
      GoRoute(
        path: '/profile/activity/:kind',
        builder: (_, state) =>
            ProfileActivityPage(kind: state.pathParameters['kind']!),
      ),
      GoRoute(
        path: '/guide',
        builder: (_, state) =>
            GuidePage(initialCategory: state.extra as String?),
      ),
      GoRoute(path: '/map', builder: (_, _) => const MapPage()),
      GoRoute(path: '/impact', builder: (_, _) => const ImpactPage()),
      GoRoute(path: '/history', builder: (_, _) => const HistoryPage()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );
}
