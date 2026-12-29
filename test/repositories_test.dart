import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/api/api_exception.dart';
import 'package:reservation_mobile/features/auth/data/auth_repository.dart';
import 'package:reservation_mobile/features/booking/data/booking_repository.dart';
import 'package:reservation_mobile/features/booking/domain/booking.dart';
import 'package:reservation_mobile/features/catalog/data/catalog_repository.dart';
import 'package:reservation_mobile/features/profile/data/profile_repository.dart';

import 'support/fakes.dart';

void main() {
  late FakeApi api;
  late MemoryStore store;
  late ApiClient client;

  setUp(() {
    api = FakeApi();
    store = MemoryStore();
    client = apiWith(api, store);
  });

  Object? sent(int index) => api.requests[index].data;

  test(
    'signing in keeps the token, signing out removes it even offline',
    () async {
      api.routes['POST /auth/login'] = (
        200,
        {'user': userJson(), 'token': 'secret'},
      );
      final auth = AuthRepository(client);

      await auth.signIn(email: 'awa@example.com', password: 'p', code: '');
      expect(store.values[ApiClient.tokenKey], 'secret');
      expect(sent(0), {'email': 'awa@example.com', 'password': 'p'});

      api.offline = true;
      await auth.signOut();
      expect(store.values, isEmpty);
    },
  );

  test('without a token nobody is signed in and nothing is asked', () async {
    expect(await AuthRepository(client).current(), isNull);
    expect(api.requests, isEmpty);
  });

  test('registration sends the consent and keeps the token', () async {
    api.routes['POST /auth/register'] = (
      201,
      {'user': userJson(), 'token': 't'},
    );

    await AuthRepository(
      client,
    ).register(name: 'Awa', email: 'awa@example.com', password: 'p', phone: '');

    expect(sent(0), containsPair('phone', null));
    expect(sent(0), containsPair('marketing_consent', false));
  });

  group('bookings offline (CL-12)', () {
    test('keeps the last list and serves it without network', () async {
      api.routes['GET /me/bookings'] = (
        200,
        {
          'data': [bookingJson()],
        },
      );
      final repository = BookingRepository(client);
      expect((await repository.mine()).fromCache, isFalse);

      api.offline = true;
      final offline = await repository.mine();
      expect(offline.fromCache, isTrue);
      expect(offline.bookings.single.number, 'R-7');
    });

    test(
      'fails when nothing was saved, and never hides a server error',
      () async {
        api.offline = true;
        await expectLater(
          BookingRepository(client).mine(),
          throwsA(isA<ApiException>()),
        );

        api.offline = false;
        store.values[BookingRepository.cacheKey] = jsonEncode([bookingJson()]);
        api.routes['GET /me/bookings'] = (
          500,
          {'code': 'server_error', 'title': 'Panne'},
        );
        await expectLater(
          BookingRepository(client).mine(),
          throwsA(isA<ApiException>()),
        );
      },
    );
  });

  test('a creation carries its idempotency key', () async {
    api.routes['POST /bookings'] = (
      201,
      {'data': bookingJson(status: 'pending')},
    );

    await BookingRepository(client).create(
      resourceId: '3',
      partySize: 2,
      when: Days(DateTime(2027, 1, 5), DateTime(2027, 1, 7)),
      idempotencyKey: 'key-1',
    );

    expect(api.requests.single.headers['Idempotency-Key'], 'key-1');
    expect(sent(0), {
      'resource_id': '3',
      'party_size': 2,
      'start_date': '2027-01-05',
      'end_date': '2027-01-07',
    });
    expect(newIdempotencyKey(), hasLength(32));
    expect(newIdempotencyKey(), isNot(newIdempotencyKey()));
  });

  test('a slot is sent in UTC when moving a booking', () async {
    api.routes['POST /bookings/7/reschedule'] = (200, {'data': bookingJson()});

    await BookingRepository(client).reschedule(
      '7',
      SlotTime(DateTime.utc(2027, 1, 6, 9), DateTime.utc(2027, 1, 6, 10)),
    );

    expect(sent(0), {'starts_at': '2027-01-06T09:00:00+00:00'});
  });

  test('the catalogue reads resources, free ones and slots', () async {
    api.routes['GET /resources'] = (
      200,
      {
        'data': [resourceJson()],
      },
    );
    api.routes['GET /search'] = (
      200,
      {
        'data': [
          {'resource_id': '3', 'available_slots': 2},
        ],
      },
    );
    api.routes['GET /resources/3/availability'] = (
      200,
      {
        'data': [slotJson('2027-01-05T09:00:00+00:00')],
      },
    );
    final catalog = CatalogRepository(client);

    expect((await catalog.resources()).single.priceAmount, 15000);
    expect(await catalog.freeOn(DateTime(2027, 1, 5), 1), {'3'});
    expect(
      (await catalog.availability(
        '3',
        DateTime(2027, 1, 4),
        DateTime(2027, 1, 10),
      )).single.available,
      isTrue,
    );
    expect(api.requests.last.queryParameters, {
      'from': '2027-01-04',
      'to': '2027-01-10',
    });
  });

  test('profile: preferences, export, devices and deletion', () async {
    api.routes['GET /me/notification-preferences'] = (
      200,
      {
        'data': {'push': true, 'reminders': false},
      },
    );
    api.routes['PUT /me/notification-preferences'] = (
      200,
      {
        'data': {'push': false, 'reminders': false},
      },
    );
    api.routes['GET /me/export'] = (
      200,
      {
        'profile': {'name': 'Awa'},
      },
    );
    api.routes['POST /me/devices'] = (204, null);
    api.routes['DELETE /me/devices'] = (204, null);
    api.routes['DELETE /me'] = (204, null);
    final profile = ProfileRepository(client);

    expect((await profile.preferences()).push, isTrue);
    expect(
      (await profile.savePreferences((push: false, reminders: false))).push,
      isFalse,
    );
    expect(await profile.export(), contains('Awa'));
    await profile.registerDevice('device');
    await profile.removeDevice('device');
    await profile.delete('p');
    expect(sent(api.requests.length - 1), {'password': 'p'});
  });
}
