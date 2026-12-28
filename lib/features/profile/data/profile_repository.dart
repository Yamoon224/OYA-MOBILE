import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/providers.dart';
import '../../auth/domain/user.dart';

typedef Preferences = ({bool push, bool reminders});

class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<User> update({
    required String name,
    String? phone,
    required bool marketingConsent,
  }) async {
    final json = await _api.patch(
      '/me',
      body: {
        'name': name,
        'phone': (phone == null || phone.isEmpty) ? null : phone,
        'marketing_consent': marketingConsent,
      },
    );
    return User.fromJson(json['user'] as Json);
  }

  Future<String> export() async =>
      const JsonEncoder.withIndent('  ').convert(await _api.get('/me/export'));

  Future<void> delete(String password) =>
      _api.delete('/me', body: {'password': password});

  Future<Preferences> preferences() async =>
      _preferences(await _api.get('/me/notification-preferences'));

  Future<Preferences> savePreferences(Preferences value) async => _preferences(
    await _api.put(
      '/me/notification-preferences',
      body: {'push': value.push, 'reminders': value.reminders},
    ),
  );

  Preferences _preferences(Json json) {
    final data = json['data'] as Json;
    return (push: data['push'] as bool, reminders: data['reminders'] as bool);
  }

  Future<void> registerDevice(String token) => _api.post(
    '/me/devices',
    body: {'token': token, 'platform': Platform.isIOS ? 'ios' : 'android'},
  );

  Future<void> removeDevice(String token) =>
      _api.delete('/me/devices', body: {'token': token});
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(apiClientProvider)),
);
