import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/api/api_exception.dart';
import 'package:reservation_mobile/core/format.dart';
import 'package:reservation_mobile/core/theme/theme.dart';

import 'support/fakes.dart';

void main() {
  setUpAll(initFormats);

  test('dates are shown in the timezone of the establishment', () {
    final instant = DateTime.parse('2027-01-05T09:00:00Z');
    expect(formatTime(instant, 'Africa/Abidjan'), '09:00');
    expect(formatTime(instant, 'Europe/Paris'), '10:00');
    expect(
      formatRange(
        instant,
        instant.add(const Duration(hours: 1)),
        'Africa/Abidjan',
      ),
      contains('09:00 - 10:00'),
    );
    expect(
      formatRange(
        DateTime.utc(2027, 1, 5),
        DateTime.utc(2027, 1, 7),
        'Africa/Abidjan',
      ),
      contains('→'),
    );
  });

  test('prices respect the decimals of the currency', () {
    expect(formatPrice(15000, 'XOF'), matches(RegExp(r'^15\s000\sXOF$')));
    expect(formatPrice(1550, 'EUR'), contains('15,50'));
  });

  test('the colours are those of the design tokens', () {
    final tokens =
        jsonDecode(File('contracts/design-tokens.json').readAsStringSync())
            as Map<String, dynamic>;
    String hex(Color c) =>
        '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    for (final (mode, t) in [('light', Tokens.light), ('dark', Tokens.dark)]) {
      final expected = (tokens['color'] as Map)[mode] as Map;
      expect(hex(t.background), expected['background']);
      expect(hex(t.surface), expected['surface']);
      expect(hex(t.text), expected['text']);
      expect(hex(t.textMuted), expected['textMuted']);
      expect(hex(t.accent), expected['accent']);
      expect(hex(t.onAccent), expected['onAccent']);
      expect(hex(t.danger), expected['danger']);
    }
    expect(buildTheme(Brightness.dark).brightness, Brightness.dark);
  });

  group('the API client', () {
    test('sends the stored token and forgets it when refused', () async {
      final api = FakeApi()
        ..routes['GET /me'] = (
          401,
          {'code': 'unauthenticated', 'title': 'Connexion requise'},
        );
      final store = MemoryStore({ApiClient.tokenKey: 'abc'});
      var expired = false;
      final client = apiWith(api, store)
        ..onSessionExpired = () => expired = true;

      await expectLater(
        client.get('/me'),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'unauthenticated'),
        ),
      );
      expect(api.requests.single.headers['Authorization'], 'Bearer abc');
      expect(store.values, isEmpty);
      expect(expired, isTrue);
    });

    test('shows the field message of a validation error', () async {
      final api = FakeApi()
        ..routes['POST /x'] = (
          422,
          {
            'code': 'validation_failed',
            'title': 'Invalide',
            'errors': {
              'email': ['Déjà pris'],
            },
          },
        );

      await expectLater(
        apiWith(api, MemoryStore()).post('/x'),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', 'Déjà pris'),
        ),
      );
    });

    test('tells a network failure apart', () async {
      final api = FakeApi()..offline = true;

      await expectLater(
        apiWith(api, MemoryStore()).get('/resources'),
        throwsA(
          isA<ApiException>().having((e) => e.isOffline, 'offline', isTrue),
        ),
      );
    });
  });
}
