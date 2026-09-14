import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_screen.dart';
import '../../features/paywall/paywall_screen.dart';
import '../../features/home/main_shell.dart';
import '../../features/review/review_args.dart';
import '../../features/review/review_screen.dart';
import '../../features/task_detail/task_detail_screen.dart';
import '../../features/voice/voice_screen.dart';
import '../../features/review/weekly_review_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/settings/widget_settings_screen.dart';
import '../../features/focus/zen_mode_screen.dart';
import '../../services/firebase_providers.dart';

/// Bridges a [Stream] to a [Listenable] so GoRouter re-evaluates redirects.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(firebaseAuthProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(auth.authStateChanges()),
    redirect: (context, state) {
      final loggedIn = auth.currentUser != null;
      final onAuth = state.matchedLocation == '/auth';
      final onSplash = state.matchedLocation == '/splash';
      
      // Let the splash screen play out its animation.
      // It will programmatically redirect to '/' when it's done.
      if (onSplash) return null;
      
      if (!loggedIn) return onAuth ? null : '/auth';
      if (onAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(path: '/', builder: (_, _) => const MainShell()),
      GoRoute(
        path: '/voice',
        builder: (_, state) => VoiceScreen(
          autoStart: state.uri.queryParameters['autostart'] == 'true',
          // The "Plan the week" launcher shortcut lands here, so the screen
          // opens already in week mode rather than making the user find the
          // toggle after they have started talking.
          planWeek: state.uri.queryParameters['week'] == 'true',
        ),
      ),
      GoRoute(
        path: '/review',
        builder: (_, state) =>
            ReviewScreen(args: state.extra as ReviewArgs),
      ),
      GoRoute(
        path: '/review_weekly',
        builder: (_, _) => const WeeklyReviewScreen(),
      ),
      GoRoute(
        path: '/task/new',
        builder: (_, _) => const TaskDetailScreen(),
      ),
      GoRoute(
        path: '/task/:id',
        builder: (_, state) =>
            TaskDetailScreen(taskId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/settings/widgets',
        builder: (_, _) => const WidgetSettingsScreen(),
      ),
      GoRoute(
        path: '/paywall',
        builder: (_, _) => const PaywallScreen(),
      ),
      GoRoute(
        path: '/zen/:id',
        builder: (_, state) =>
            ZenModeScreen(taskId: state.pathParameters['id']!),
      ),
    ],
  );
});
