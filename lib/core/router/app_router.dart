import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/state/auth_providers.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/signup_screen.dart';
import '../../features/rooms/state/room_providers.dart';
import '../../features/rooms/ui/room_gate_screen.dart';
import '../../features/settings/ui/settings_screen.dart';
import '../widgets/screen_placeholder.dart';
import 'app_shell.dart';
import 'splash_screen.dart';
import 'tab_pages.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the person or their room changes.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authUserProvider, (_, _) => refresh.value++);
  ref.listen(currentRoomProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/room',
        builder: (context, state) => const RoomGateScreen(),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            TabPages(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const ScreenPlaceholder(
                  title: 'Today',
                  message: 'Your plan for the day will appear here.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const ScreenPlaceholder(
                  title: 'History',
                  message: 'Earlier days will appear here.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Decides where a person belongs: signed out people go to log in, people
/// without a room go to the room screen, everyone else goes into the app.
String? _redirect(Ref ref, String location) {
  final user = ref.read(authUserProvider);
  if (user.isLoading) {
    return location == '/splash' ? null : '/splash';
  }
  if (user.value == null) {
    return location == '/login' || location == '/signup' ? null : '/login';
  }

  final room = ref.read(currentRoomProvider);
  if (room.isLoading || room.hasError) {
    return location == '/splash' ? null : '/splash';
  }
  if (room.value == null) {
    return location == '/room' ? null : '/room';
  }

  const entryPaths = {'/splash', '/login', '/signup', '/room'};
  return entryPaths.contains(location) ? '/today' : null;
}
