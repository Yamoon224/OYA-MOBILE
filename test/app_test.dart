import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/app.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/l10n/strings.dart';
import 'package:reservation_mobile/features/booking/data/booking_repository.dart';

import 'package:reservation_mobile/features/transport/data/transport_repository.dart';
import 'package:reservation_mobile/features/transport/presentation/transport_controllers.dart';

import 'support/fakes.dart';

void main() {
  setUpAll(initFormats);

  late FakeApi api;
  late MemoryStore store;

  setUp(() {
    api = FakeApi()
      ..routes['GET /resources'] = (
        200,
        {
          'data': [resourceJson()],
        },
      )
      ..routes['GET /resources/3'] = (200, {'data': resourceJson()})
      ..routes['GET /resources/3/availability'] = (
        200,
        {
          'data': [
            slotJson('2027-01-05T09:00:00+00:00'),
            slotJson('2027-01-05T10:00:00+00:00', available: false),
          ],
        },
      )
      ..routes['GET /me'] = (200, {'user': userJson()})
      ..routes['GET /me/favorites'] = (200, {'data': <Object>[]})
      ..routes['PUT /me/favorites/3'] = (204, null)
      ..routes['GET /me/bookings'] = (
        200,
        {
          'data': [bookingJson()],
        },
      )
      ..routes['GET /bookings/7'] = (200, {'data': bookingJson()})
      ..routes['GET /bookings/8'] = (
        200,
        {'data': bookingJson(id: '8', status: 'pending')},
      )
      ..routes['POST /bookings'] = (
        201,
        {'data': bookingJson(id: '8', status: 'pending')},
      )
      ..routes['POST /bookings/7/cancel'] = (
        200,
        {'data': bookingJson(status: 'cancelled')},
      )
      ..routes['POST /auth/login'] = (200, {'user': userJson(), 'token': 't'})
      ..routes['POST /auth/logout'] = (204, null)
      ..routes['GET /me/notification-preferences'] = (
        200,
        {
          'data': {'push': true, 'reminders': true},
        },
      );
    store = MemoryStore();
  });

  Future<void> start(
    WidgetTester tester, {
    bool signedIn = false,
    List<Override> extra = const [],
  }) async {
    if (signedIn) store.values[ApiClient.tokenKey] = 't';
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...overrides(api, store), ...extra],
        child: const ReservationApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a visitor picks a slot, signs in and books it', (tester) async {
    await start(tester);
    await tap(tester, find.text('Salle Baobab'));
    expect(find.textContaining(S.full), findsOneWidget);

    await tap(tester, find.text('09:00'));
    expect(find.text(S.summary), findsOneWidget);

    await tap(tester, find.widgetWithText(OutlinedButton, S.signIn));
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.enterText(
      // The guest form, under the sheet, has an e-mail field of its own.
      find.widgetWithText(TextFormField, S.email).last,
      'awa@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, S.password),
      'mot-de-passe-demo',
    );
    await tap(tester, find.widgetWithText(FilledButton, S.signIn));

    await tap(tester, find.text(S.confirmBooking));
    expect(find.text('En attente'), findsOneWidget);
    expect(
      api.requests.where((r) => r.method == 'POST' && r.path == '/bookings'),
      hasLength(1),
    );
  });

  testWidgets('a visitor books without an account, then cancels', (
    tester,
  ) async {
    api.routes['POST /guest/bookings'] = (
      201,
      {'data': bookingJson(), 'access_token': 'secret'},
    );
    api.routes['GET /guest/bookings/7'] = (200, {'data': bookingJson()});
    api.routes['POST /guest/bookings/7/cancel'] = (
      200,
      {'data': bookingJson(status: 'cancelled')},
    );
    await start(tester);
    await tap(tester, find.text('Salle Baobab'));
    await tap(tester, find.text('09:00'));

    for (final (label, value) in [
      (S.name, 'Awa Koné'),
      (S.email, 'awa@example.com'),
      (S.guestPhone, '+225 07 00 00 00 00'),
    ]) {
      await tester.enterText(find.widgetWithText(TextFormField, label), value);
    }
    await tap(tester, find.widgetWithText(FilledButton, S.guestSubmit));
    expect(find.textContaining('R-7'), findsOneWidget);
    expect(store.values[BookingRepository.guestKey], contains('secret'));

    api.routes['GET /guest/bookings/7'] = (
      200,
      {'data': bookingJson(status: 'cancelled')},
    );
    await tap(tester, find.text(S.cancelBooking));
    await tap(tester, find.widgetWithText(FilledButton, S.cancelBooking));

    expect(find.text(S.status['cancelled']!), findsOneWidget);
    final cancel = api.requests.singleWhere((r) => r.path.endsWith('/cancel'));
    expect(cancel.headers['X-Booking-Token'], 'secret');
  });

  testWidgets('the heart saves a resource; a visitor is asked to sign in', (
    tester,
  ) async {
    await start(tester, signedIn: true);
    await tap(tester, find.byTooltip('${S.addFavorite} Salle Baobab').first);
    expect(
      api.requests.any((r) => r.method == 'PUT' && r.path == '/me/favorites/3'),
      isTrue,
    );
    await tap(tester, find.text(S.favorites));
    expect(find.text('Salle Baobab'), findsWidgets);
  });

  testWidgets('a visitor tapping the heart is sent to sign in', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip('${S.addFavorite} Salle Baobab').first);
    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
  });

  testWidgets('a traveller asks a nearby taxi, then calls its driver', (
    tester,
  ) async {
    Map<String, Object?> ride(String status) => {
      'data': {
        'id': 'r1',
        'number': 'TX-1',
        'status': status,
        'destination': 'Hôtel Ivoire',
        'price': null,
        'driver': {
          'name': 'Koffi Yao',
          'phone': '+225 07 11',
          'vehicle': 'Toyota',
          'plate': 'DEMO-001',
        },
      },
      'access_token': 'secret',
    };
    api.routes['GET /transport/fares'] = (200, {'data': <Object>[]});
    api.routes['GET /transport/taxis'] = (
      200,
      {
        'data': [
          {
            'id': 't1',
            'driver': 'Koffi',
            'vehicle': 'Toyota',
            'seats': 4,
            'distance_km': 0.7,
            'live': true,
          },
        ],
      },
    );
    api.routes['POST /transport/rides'] = (201, ride('requested'));
    api.routes['GET /transport/rides/r1'] = (200, ride('accepted'));
    final dialled = <String>[];
    await start(
      tester,
      extra: [
        locatorProvider.overrideWithValue(
          () async => (latitude: 5.261, longitude: -3.926),
        ),
        dialerProvider.overrideWithValue((phone) async => dialled.add(phone)),
      ],
    );

    await tap(tester, find.text(S.taxi));
    await tap(tester, find.widgetWithText(FilledButton, S.locate));
    await tap(tester, find.text('Koffi · Toyota'));
    for (final (label, value) in [
      (S.destination, 'Hôtel Ivoire'),
      (S.name, 'Jane'),
      (S.guestPhone, '+33 6 00 00 00 00'),
    ]) {
      await tester.enterText(find.widgetWithText(TextFormField, label), value);
    }
    await tap(tester, find.widgetWithText(FilledButton, S.requestTaxi));
    await tap(tester, find.text('${S.callDriver} Koffi Yao'));

    expect(find.text(S.rideStatus['accepted']!), findsOneWidget);
    expect(dialled, ['+225 07 11']);
    final asked = api.requests.singleWhere((r) => r.method == 'POST');
    expect((asked.data as Map)['taxi_id'], 't1');
    expect(store.values[TransportRepository.rideKey], contains('secret'));
  });

  testWidgets('signing up is a bottom sheet too', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip(S.profile));
    await tap(tester, find.text(S.signIn));
    await tap(tester, find.widgetWithText(TextButton, S.register));

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.widgetWithText(TextFormField, S.phone), findsOneWidget);
  });

  testWidgets('a forgotten password asks for the address, then says so', (
    tester,
  ) async {
    api.routes['POST /auth/forgot-password'] = (202, {});
    await start(tester);
    await tap(tester, find.byTooltip(S.profile));
    await tap(tester, find.text(S.signIn));
    await tap(tester, find.text(S.forgotPassword));
    await tester.enterText(find.byType(TextFormField).last, 'awa@example.com');
    await tap(tester, find.text(S.sendLink));
    expect(find.text(S.resetSent), findsOneWidget);
  });

  testWidgets('booking waits until the e-mail address is confirmed', (
    tester,
  ) async {
    api.routes['GET /me'] = (
      200,
      {
        'user': {...userJson(), 'email_verified': false},
      },
    );
    api.routes['POST /auth/email/resend'] = (204, null);
    await start(tester, signedIn: true);
    await tap(tester, find.text('Salle Baobab').last);
    await tap(tester, find.text('09:00'));
    expect(find.text(S.confirmBooking), findsNothing);
    await tap(tester, find.text(S.resend));

    api.routes['GET /me'] = (200, {'user': userJson()});
    await tap(tester, find.text(S.verified));

    expect(find.text(S.confirmBooking), findsOneWidget);
    expect(api.requests.any((r) => r.path == '/auth/email/resend'), isTrue);
  });

  testWidgets('a taken slot keeps the user on the summary with the reason', (
    tester,
  ) async {
    api.routes['POST /bookings'] = (
      409,
      {'code': 'slot_unavailable', 'title': S.slotTaken},
    );
    await start(tester, signedIn: true);
    await tap(tester, find.text('Salle Baobab').last);
    await tap(tester, find.text('09:00'));
    await tap(tester, find.text(S.confirmBooking));

    expect(find.text(S.slotTaken), findsOneWidget);
    expect(find.text(S.summary), findsOneWidget);
  });

  testWidgets(
    'home is personalised and a booking can be cancelled after confirmation',
    (tester) async {
      await start(tester, signedIn: true);
      expect(find.text('${S.hello} Awa'), findsOneWidget);

      await tap(tester, find.text(S.nextBooking));
      await tap(tester, find.text(S.cancelBooking));
      expect(find.text(S.cancelConfirm), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, S.cancelBooking));

      expect(api.requests.any((r) => r.path == '/bookings/7/cancel'), isTrue);
    },
  );

  testWidgets('offline, saved bookings are readable but cannot be changed', (
    tester,
  ) async {
    await start(tester, signedIn: true);
    api.offline = true;
    await tap(tester, find.text(S.bookingsTab));
    expect(store.values[BookingRepository.cacheKey], isNotNull);

    await tester.fling(find.byType(ListView).last, const Offset(0, 500), 1000);
    await tester.pumpAndSettle();
    expect(find.text(S.offlineCopy), findsOneWidget);

    await tap(tester, find.text('Salle Baobab').last);
    expect(find.text(S.cancelBooking), findsNothing);
  });

  testWidgets('light even on a dark device, until the user chooses dark', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    Brightness shown() =>
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

    await start(tester);
    expect(shown(), Brightness.light);

    await tap(tester, find.byTooltip(S.profile));
    await tap(tester, find.text(S.darkTheme));
    expect(shown(), Brightness.dark);
    expect(store.values['theme'], 'dark');
  });
  testWidgets('signing out clears what the device kept', (tester) async {
    await start(tester, signedIn: true);
    await tap(tester, find.byTooltip(S.profile));
    expect(find.text('awa@example.com'), findsOneWidget);
    expect(find.text(S.reminders), findsOneWidget);

    await tap(tester, find.text(S.signOut));

    expect(store.values, isEmpty);
    expect(find.widgetWithText(FilledButton, S.signIn), findsOneWidget);
  });
}
