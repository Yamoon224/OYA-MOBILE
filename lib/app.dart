import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/theme_mode.dart';
import 'core/l10n/strings.dart';
import 'core/theme/theme.dart';
import 'features/auth/presentation/auth_screens.dart';
import 'features/booking/presentation/booking_screen.dart';
import 'features/booking/presentation/bookings_screen.dart';
import 'features/booking/presentation/confirm_screen.dart';
import 'features/booking/presentation/guest_booking_screen.dart';
import 'features/catalog/presentation/home_screen.dart';
import 'features/catalog/presentation/resource_screen.dart';
import 'features/catalog/presentation/search_screen.dart';
import 'features/favorites/presentation/favorites_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/transport/presentation/transport_screen.dart';

GoRouter buildRouter() => GoRouter(
  routes: [
    // The tabs of the site on a phone.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        // A larger system font would break the labels in two.
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1,
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: S.home,
              ),
              NavigationDestination(
                icon: Icon(Icons.search),
                selectedIcon: Icon(Icons.search),
                label: S.search,
              ),
              NavigationDestination(
                icon: Icon(Icons.local_taxi_outlined),
                selectedIcon: Icon(Icons.local_taxi),
                label: S.taxi,
              ),
              NavigationDestination(
                icon: Icon(Icons.event_available_outlined),
                selectedIcon: Icon(Icons.event_available),
                label: S.bookingsTab,
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: S.favorites,
              ),
            ],
          ),
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/taxi', builder: (_, _) => const TransportScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bookings',
              builder: (_, _) => const BookingsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (_, _) => const FavoritesScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
    GoRoute(
      path: '/resources/:id',
      builder: (_, state) => ResourceScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(path: '/confirm', builder: (_, _) => const ConfirmScreen()),
    GoRoute(
      path: '/bookings/:id',
      builder: (_, state) => BookingScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/guest/:id',
      builder: (_, state) =>
          GuestBookingScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (_, state) => _SheetPage(
        key: state.pageKey,
        child: LoginScreen(from: state.uri.queryParameters['from']),
      ),
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (_, state) => _SheetPage(
        key: state.pageKey,
        child: RegisterScreen(from: state.uri.queryParameters['from']),
      ),
    ),
    GoRoute(
      path: '/forgot-password',
      pageBuilder: (_, state) => _SheetPage(
        key: state.pageKey,
        child: ForgotPasswordScreen(email: state.extra as String? ?? ''),
      ),
    ),
  ],
);

/// A route shown as a bottom sheet, over the screen that asked for it.
class _SheetPage extends Page<void> {
  const _SheetPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => ModalBottomSheetRoute<void>(
    settings: this,
    builder: (_) => child,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
  );
}

class ReservationApp extends ConsumerStatefulWidget {
  const ReservationApp({super.key});

  @override
  ConsumerState<ReservationApp> createState() => _ReservationAppState();
}

class _ReservationAppState extends ConsumerState<ReservationApp> {
  final _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: S.appName,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: ref.watch(themeModeProvider),
    locale: const Locale('fr', 'FR'),
    supportedLocales: const [Locale('fr', 'FR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: _router,
  );
}
