import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/app.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/l10n/strings.dart';
import 'package:reservation_mobile/core/push/push_tokens.dart';
import 'package:reservation_mobile/features/booking/domain/booking.dart';
import 'package:reservation_mobile/features/booking/domain/ics.dart';
import 'package:reservation_mobile/features/booking/presentation/calendar_export.dart';
import 'package:reservation_mobile/features/catalog/data/catalog_repository.dart';

import 'support/fakes.dart';

void main() {
  setUpAll(initFormats);

  late FakeApi api;
  late MemoryStore store;
  late List<String> exported;

  setUp(() {
    exported = [];
    store = MemoryStore();
    api = FakeApi()
      ..routes['GET /resources'] = (
        200,
        {
          'data': [
            resourceJson(),
            {
              ...resourceJson(),
              'id': '4',
              'name': 'Bureau Acacia',
              'type': 'desk',
              'capacity': 1,
              'establishment': {
                'id': '2',
                'name': 'Annexe',
                'timezone': 'Africa/Abidjan',
              },
            },
          ],
        },
      )
      ..routes['GET /resources/3'] = (
        200,
        {
          'data': {...resourceJson(), 'auto_confirm': false},
        },
      )
      ..routes['GET /resources/3/availability'] = (
        200,
        {
          'data': [
            slotJson('2027-01-05T09:00:00+00:00'),
            slotJson('2027-01-05T11:00:00+00:00'),
          ],
        },
      )
      ..routes['GET /me'] = (200, {'user': userJson()})
      ..routes['GET /me/bookings'] = (
        200,
        {
          'data': [bookingJson()],
        },
      )
      ..routes['GET /bookings/7'] = (200, {'data': bookingJson()})
      ..routes['POST /bookings'] = (
        409,
        {'code': 'slot_unavailable', 'title': S.slotTaken},
      );
  });

  Future<void> start(WidgetTester tester, {bool signedIn = false}) async {
    if (signedIn) store.values[ApiClient.tokenKey] = 't';
    tester.view.physicalSize = const Size(1080, 3600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides(api, store),
          calendarExportProvider.overrideWithValue(
            (name, ics) async => exported.add('$name\n$ics'),
          ),
        ],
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

  testWidgets('the catalogue is filtered by establishment, type and people', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text(S.search));
    await tap(tester, find.text(S.searchExpand));
    expect(find.text('Bureau Acacia'), findsOneWidget);

    await tap(tester, find.byType(DropdownButtonFormField<int>));
    await tap(tester, find.text('4').last);
    expect(find.text('Bureau Acacia'), findsNothing);
    expect(find.text('Salle Baobab'), findsOneWidget);

    await tap(tester, find.byType(DropdownButtonFormField<String?>).last);
    await tap(tester, find.text('desk').last);
    expect(find.text(S.noResource), findsOneWidget);
  });

  testWidgets('a resource shows its conditions before booking', (tester) async {
    await start(tester);
    await tap(tester, find.text('Salle Baobab'));

    expect(find.textContaining(S.freeCancellation), findsOneWidget);
    expect(find.text(S.manualConfirmation), findsOneWidget);
  });

  testWidgets('a taken slot offers the nearest free ones', (tester) async {
    await start(tester, signedIn: true);
    await tap(tester, find.text('Salle Baobab').last);
    await tap(tester, find.text('09:00'));
    await tap(tester, find.text(S.confirmBooking));
    expect(find.text(S.nearestSlots), findsOneWidget);

    await tap(tester, find.textContaining('11:00 - 12:00'));

    expect(find.text(S.nearestSlots), findsNothing);
    expect(find.textContaining('11:00 - 12:00'), findsOneWidget);
  });

  testWidgets('a manually confirmed booking cannot be moved but goes to the '
      'agenda', (tester) async {
    await start(tester, signedIn: true);
    await tap(tester, find.text(S.nextBooking));
    expect(find.text(S.reschedule), findsNothing);

    await tap(tester, find.text(S.addToCalendar));

    expect(exported.single, contains('DTSTART:20270105T090000Z'));
  });

  test('the whole catalogue is read, in pages the API accepts', () async {
    api.sequences['GET /resources'] = [
      (
        200,
        {
          'data': List.generate(
            CatalogRepository.pageSize,
            (_) => resourceJson(),
          ),
        },
      ),
    ];

    final all = await CatalogRepository(apiWith(api, store)).resources();

    // The full first page, then the two resources of the second one.
    expect(all, hasLength(CatalogRepository.pageSize + 2));
    expect(
      api.requests.map((r) => r.queryParameters['per_page']),
      everyElement(lessThanOrEqualTo(50)),
    );
  });

  test('a slot is sent in the format the API accepts', () {
    final when = SlotTime(
      DateTime.parse('2027-01-05T10:00:00+01:00'),
      DateTime.parse('2027-01-05T11:00:00+01:00'),
    );

    expect(when.toJson(), {'starts_at': '2027-01-05T09:00:00+00:00'});
  });

  test('a calendar file escapes text and uses UTC', () {
    final booking = Booking.fromJson({
      ...bookingJson(),
      'resource': {'id': '3', 'name': 'Salle; A, B'},
    });

    final ics = toIcs(booking, DateTime.utc(2027, 1, 4, 8));

    expect(ics, contains('DTSTAMP:20270104T080000Z'));
    expect(ics, contains(r'SUMMARY:Salle\; A\, B (R-7)'));
  });

  test('push stays off until a Firebase project is given', () async {
    expect(pushTokensFromEnvironment(), isA<NoPushTokens>());
    expect(await pushTokensFromEnvironment().token(), isNull);
  });
}
