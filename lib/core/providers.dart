import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'config.dart';
import 'push/push_tokens.dart';
import 'storage/secure_store.dart';

final secureStoreProvider = Provider<SecureStore>(
  (ref) => const DeviceSecureStore(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: apiUrl, store: ref.watch(secureStoreProvider)),
);

final pushTokensProvider = Provider<PushTokens>((ref) => const NoPushTokens());

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
