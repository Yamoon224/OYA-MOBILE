import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservation_mobile/core/api/api_client.dart';
import 'package:reservation_mobile/core/theme/theme.dart';
import 'package:reservation_mobile/features/reviews/reviews.dart';

import 'support/fakes.dart';

void main() {
  test('reads the ratings, what I wrote, and sends my review', () async {
    final api = FakeApi()
      ..routes['GET /resources/3/reviews'] = (
        200,
        {
          'data': [
            {'id': 'r1', 'author': 'Awa', 'rating': 4, 'comment': 'Très bien.'},
          ],
          'summary': {'count': 1, 'average': 4},
        },
      )
      ..routes['GET /me/reviews/3'] = (
        200,
        {
          'data': {'refusal': 'review_without_stay', 'review': null},
        },
      )
      ..routes['PUT /me/reviews/3'] = (204, null);
    final repository = ReviewsRepository(
      ApiClient(baseUrl: 'http://api', store: MemoryStore(), adapter: api),
    );

    final data = await repository.load('3', signedIn: true, perPage: 4);
    expect(data.average, 4);
    expect(data.items.single['author'], 'Awa');
    expect(data.refusal, 'review_without_stay');

    await repository.save('3', 5, 'Accueil parfait.');
    expect(api.requests.last.method, 'PUT');
    expect(api.requests.last.path, '/me/reviews/3');
  });

  testWidgets('publishes a note and a comment, and refuses an empty one', (
    tester,
  ) async {
    final api = FakeApi()..routes['PUT /me/reviews/3'] = (204, null);
    final repository = ReviewsRepository(
      ApiClient(baseUrl: 'http://api', store: MemoryStore(), adapter: api),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewsRepositoryProvider.overrideWithValue(repository),
          reviewsProvider.overrideWith(
            (ref, key) async => const ReviewsData(
              items: [],
              total: 0,
              average: null,
              signedIn: true,
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: const Scaffold(
            body: SingleChildScrollView(child: ReviewsSection('3')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Publier mon avis'));
    await tester.tap(find.text('Publier mon avis'));
    await tester.pump();
    expect(api.requests, isEmpty);

    await tester.tap(find.byTooltip('4 sur 5'));
    await tester.enterText(find.byType(TextField), 'Très bon accueil.');
    await tester.ensureVisible(find.text('Publier mon avis'));
    await tester.tap(find.text('Publier mon avis'));
    await tester.pumpAndSettle();

    expect(api.requests.single.method, 'PUT');
    expect(find.text('Merci, votre avis est publié.'), findsOneWidget);
  });
}
