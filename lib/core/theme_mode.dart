import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'storage/secure_store.dart';

/// Light by default, whatever the device says. Dark is the user's own choice.
class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._store) : super(ThemeMode.light) {
    _restore();
  }

  static const _key = 'theme';
  final SecureStore _store;

  Future<void> _restore() async {
    final saved = await _store.read(_key);
    if (mounted && saved == 'dark') state = ThemeMode.dark;
  }

  Future<void> setDark(bool dark) async {
    state = dark ? ThemeMode.dark : ThemeMode.light;
    await _store.write(_key, dark ? 'dark' : 'light');
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>(
  (ref) => ThemeModeController(ref.watch(secureStoreProvider)),
);
