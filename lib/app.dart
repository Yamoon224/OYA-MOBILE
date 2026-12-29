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
import 'features/catalog/presentation/home_screen.dart';
import 'features/catalog/presentation/resource_screen.dart';
import 'features/profile/presentation/profile_screen.dart';

GoRouter buildRouter() => GoRouter(
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: S.home,
            ),
            NavigationDestination(
              icon: Icon(Icons.event_note_outlined),
              label: S.myBookings,
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: S.profile,
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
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
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/resources/:id',
      builder: (_, state) =>
          ResourceScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(path: '/confirm', builder: (_, _) => const ConfirmScreen()),
    GoRoute(
      path: '/bookings/:id',
      builder: (_, state) =>
          BookingScreen(id: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(
      path: '/login',
      builder: (_, state) =>
          LoginScreen(from: state.uri.queryParameters['from']),
    ),
    GoRoute(
      path: '/register',
      builder: (_, state) =>
          RegisterScreen(from: state.uri.queryParameters['from']),
    ),
  ],
);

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
