import 'dart:convert';
import 'dart:math';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../domain/booking.dart';

/// Bookings shown to the user; [fromCache] means the server could not be reached.
class BookingList {
  const BookingList(this.bookings, {this.fromCache = false});

  final List<Booking> bookings;
  final bool fromCache;
}

/// A key sent with a creation so that a retry never books twice.
String newIdempotencyKey() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class BookingRepository {
  BookingRepository(this._api);

  static const cacheKey = 'bookings_cache';

  /// The bookings made without an account: identifier to secret.
  static const guestKey = 'guest_bookings';

  final ApiClient _api;

  /// The latest bookings, or the copy kept on the device when offline.
  Future<BookingList> mine() async {
    try {
      final data = (await _api.get('/me/bookings'))['data'] as List;
      await _api.store.write(cacheKey, jsonEncode(data));
      return BookingList(_parse(data));
    } on ApiException catch (error) {
      final cached = error.isOffline ? await _api.store.read(cacheKey) : null;
      if (cached == null) rethrow;
      return BookingList(_parse(jsonDecode(cached) as List), fromCache: true);
    }
  }

  List<Booking> _parse(List<dynamic> data) => [
    for (final item in data) Booking.fromJson(item as Json),
  ];

  Future<void> clearCache() => _api.store.delete(cacheKey);

  Future<Booking> find(String id) async =>
      _one(await _api.get('/bookings/$id'));

  Future<Booking> create({
    required String resourceId,
    required int partySize,
    required When when,
    required String idempotencyKey,
  }) async => _one(
    await _api.post(
      '/bookings',
      body: {
        'resource_id': resourceId,
        'party_size': partySize,
        ...when.toJson(),
      },
      headers: {'Idempotency-Key': idempotencyKey},
    ),
  );

  Future<Booking> cancel(String id) async =>
      _one(await _api.post('/bookings/$id/cancel'));

  Future<Booking> reschedule(String id, When when) async =>
      _one(await _api.post('/bookings/$id/reschedule', body: when.toJson()));

  Future<Booking> createAsGuest({
    required String resourceId,
    required int partySize,
    required When when,
    required String idempotencyKey,
    required GuestContact contact,
  }) async {
    final json = await _api.post(
      '/guest/bookings',
      body: {
        'resource_id': resourceId,
        'party_size': partySize,
        ...when.toJson(),
        'customer_name': contact.name,
        'customer_email': contact.email,
        'customer_phone': contact.phone,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    final booking = _one(json);
    // Without an account this secret is the only way back to the booking.
    await _api.store.write(
      guestKey,
      jsonEncode({
        ...await _guestTokens(),
        booking.id: json['access_token'] as String,
      }),
    );
    return booking;
  }

  /// The bookings made on this device without an account.
  Future<List<Booking>> guestBookings() async {
    final found = <Booking>[];
    for (final MapEntry(key: id, value: token)
        in (await _guestTokens()).entries) {
      try {
        found.add(
          _one(
            await _api.get(
              '/guest/bookings/$id',
              headers: {'X-Booking-Token': token},
            ),
          ),
        );
      } on ApiException catch (error) {
        if (error.status != 404) rethrow;
      }
    }
    return found..sort((a, b) => b.startsAt.compareTo(a.startsAt));
  }

  Future<void> cancelGuest(String id) async {
    await _api.post(
      '/guest/bookings/$id/cancel',
      headers: {'X-Booking-Token': (await _guestTokens())[id] ?? ''},
    );
  }

  Future<Map<String, String>> _guestTokens() async {
    final saved = await _api.store.read(guestKey);
    return saved == null
        ? {}
        : Map<String, String>.from(jsonDecode(saved) as Map);
  }

  Booking _one(Json json) => Booking.fromJson(json['data'] as Json);
}
