import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:reservation_mobile/core/l10n/strings.dart';
import 'package:reservation_mobile/core/storage/secure_store.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/main.dart' as app;

/// The booking journey on a device, against a running API with the demonstration
/// data (`composer setup`). See the README.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Waits for the network: there is nothing to settle until the answer is in.
  Future<void> wait(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 150 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final shown = [
      for (final w in tester.widgetList<Text>(find.byType(Text))) w.data,
    ];
    expect(finder, findsWidgets, reason: 'On screen: $shown');
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await wait(tester, finder);
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  testWidgets('a client signs in, books a slot and cancels it', (tester) async {
    await const DeviceSecureStore().delete(ApiClient.tokenKey);
    await app.main();

    await tap(tester, find.text(S.profile));
    await tap(tester, find.widgetWithText(FilledButton, S.signIn));
    await tester.enterText(
      find.widgetWithText(TextFormField, S.email),
      'client@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, S.password),
      'mot-de-passe-demo',
    );
    await tap(tester, find.widgetWithText(FilledButton, S.signIn));

    await tap(tester, find.text(S.home));
    await tap(tester, find.widgetWithText(ListTile, 'Salle Baobab'));
    // The next week, where the minimum notice cannot rule every slot out.
    await tap(tester, find.byTooltip(S.nextWeek));
    final free = find.byWidgetPredicate(
      (w) => w is OutlinedButton && w.enabled,
    );
    await tap(tester, free);
    await tap(tester, find.text(S.confirmBooking));
    await wait(tester, find.text(S.status['pending']!));

    await tap(tester, find.text(S.cancelBooking));
    await tap(tester, find.widgetWithText(FilledButton, S.cancelBooking));
    await wait(tester, find.text(S.status['cancelled']!));
  });
}
