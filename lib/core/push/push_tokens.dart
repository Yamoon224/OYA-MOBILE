import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Source of the device push token.
///
/// Push needs a Firebase project owned by the operator. Its identifiers are given
/// at build time; without them [NoPushTokens] is used and nothing is registered.
abstract interface class PushTokens {
  Future<String?> token();
}

class NoPushTokens implements PushTokens {
  const NoPushTokens();

  @override
  Future<String?> token() async => null;
}

class FirebasePushTokens implements PushTokens {
  FirebasePushTokens(this.options);

  final FirebaseOptions options;

  /// A device without push (permission refused, no Google services) gives no token.
  @override
  Future<String?> token() async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: options);
      await FirebaseMessaging.instance.requestPermission();
      // The API sends to registration tokens; the installation id flow that
      // replaces them would need another server call.
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }
}

/// Push as configured by `--dart-define=FIREBASE_...`.
PushTokens pushTokensFromEnvironment() {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  if ([apiKey, appId, senderId, projectId].contains('')) {
    return const NoPushTokens();
  }

  return FirebasePushTokens(
    const FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
    ),
  );
}
