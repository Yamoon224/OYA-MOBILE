import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../booking/presentation/booking_controllers.dart';
import '../../profile/data/profile_repository.dart';
import '../data/auth_repository.dart';
import '../domain/user.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

/// The signed-in user. Screens read it, and only this class changes it.
class AuthController extends AsyncNotifier<User?> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<User?> build() async {
    ref.watch(apiClientProvider).onSessionExpired = () =>
        state = const AsyncData(null);
    final user = await _repository.current();
    // A token can change between two starts: register it again.
    if (user != null) unawaited(_registerDevice());
    return user;
  }

  Future<void> signIn({
    required String email,
    required String password,
    String? code,
  }) async {
    final user = await _repository.signIn(
      email: email,
      password: password,
      code: code,
    );
    await _opened(user);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    bool marketingConsent = false,
  }) async {
    final user = await _repository.register(
      name: name,
      email: email,
      password: password,
      phone: phone,
      marketingConsent: marketingConsent,
    );
    await _opened(user);
  }

  /// Reads the account again, after the address was confirmed by e-mail.
  Future<void> reload() async => state = AsyncData(await _repository.current());

  void replace(User user) => state = AsyncData(user);

  Future<void> signOut() async {
    final token = await ref.read(pushTokensProvider).token();
    if (token != null) {
      await ref
          .read(profileRepositoryProvider)
          .removeDevice(token)
          .catchError((_) {});
    }
    await _repository.signOut();
    await closed();
  }

  /// Removes what this device kept about the account.
  Future<void> closed() async {
    await ref.read(bookingRepositoryProvider).clearCache();
    state = const AsyncData(null);
  }

  Future<void> _opened(User user) async {
    state = AsyncData(user);
    await _registerDevice();
  }

  Future<void> _registerDevice() async {
    final token = await ref.read(pushTokensProvider).token();
    if (token != null) {
      await ref
          .read(profileRepositoryProvider)
          .registerDevice(token)
          .catchError((_) {});
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthController, User?>(
  AuthController.new,
);
