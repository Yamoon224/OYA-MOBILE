import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/providers.dart';
import 'package:reservation_mobile/core/storage/secure_store.dart';
import 'package:timezone/data/latest.dart' as tz;

Future<void> initFormats() async {
  tz.initializeTimeZones();
  await initializeDateFormatting('fr_FR');
}

class MemoryStore implements SecureStore {
  MemoryStore([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Answers API calls from a table of `"METHOD /path"` to `(status, body)`.
class FakeApi implements HttpClientAdapter {
  final Map<String, (int, Object?)> routes = {};
  final List<RequestOptions> requests = [];

  /// Answers given one after the other, before [routes].
  final Map<String, List<(int, Object?)>> sequences = {};
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancel,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final key = '${options.method} ${options.path}';
    final queued = sequences[key];
    final (status, body) = queued != null && queued.isNotEmpty
        ? queued.removeAt(0)
        : routes[key] ?? (404, {'code': 'not_found', 'title': 'Absent'});

    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [
          status < 400 ? 'application/json' : 'application/problem+json',
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient apiWith(FakeApi api, MemoryStore store) =>
    ApiClient(baseUrl: 'http://api.test', store: store, adapter: api);

List<Override> overrides(FakeApi api, MemoryStore store) => [
  secureStoreProvider.overrideWithValue(store),
  apiClientProvider.overrideWithValue(apiWith(api, store)),
  clockProvider.overrideWithValue(() => DateTime.utc(2027, 1, 4, 8)),
];

Map<String, Object?> userJson() => {
  'id': '1',
  'name': 'Awa',
  'email': 'awa@example.com',
  'phone': null,
  'marketing_consent': false,
  'email_verified': true,
};

Map<String, Object?> resourceJson({String mode = 'slot'}) => {
  'id': '3',
  'name': 'Salle Baobab',
  'type': 'room',
  'description': 'Grande salle',
  'mode': mode,
  'capacity': 8,
  'price': {'amount': 15000, 'currency': 'XOF'},
  'cancellation_hours': 24,
  'auto_confirm': true,
  'establishment': {
    'id': '1',
    'name': 'Espace Démo',
    'timezone': 'Africa/Abidjan',
  },
  'photos': <Object>[],
};

Map<String, Object?> bookingJson({
  String id = '7',
  String status = 'confirmed',
  String start = '2027-01-05T09:00:00+00:00',
}) => {
  'id': id,
  'number': 'R-$id',
  'status': status,
  'resource': {'id': '3', 'name': 'Salle Baobab'},
  'timezone': 'Africa/Abidjan',
  'starts_at': start,
  'ends_at': DateTime.parse(
    start,
  ).add(const Duration(hours: 1)).toIso8601String(),
  'party_size': 2,
  'price': {'amount': 15000, 'currency': 'XOF'},
};

Map<String, Object?> slotJson(String start, {bool available = true}) => {
  'starts_at': start,
  'ends_at': DateTime.parse(
    start,
  ).add(const Duration(hours: 1)).toIso8601String(),
  'available': available,
  'remaining': available ? 1 : 0,
};
