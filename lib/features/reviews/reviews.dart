import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers.dart';
import '../../core/theme/theme.dart';
import '../auth/presentation/auth_controller.dart';

/// The ratings and comments of a resource, and what the signed-in person wrote.
class ReviewsData {
  const ReviewsData({
    required this.items,
    required this.total,
    required this.average,
    required this.signedIn,
    this.refusal,
    this.mine,
  });

  final List<Json> items;
  final int total;
  final num? average;
  final bool signedIn;

  /// Why this person may not write, null when they may.
  final String? refusal;
  final Json? mine;
}

class ReviewsRepository {
  ReviewsRepository(this._api);

  final ApiClient _api;

  Future<ReviewsData> load(
    String id, {
    required bool signedIn,
    required int perPage,
  }) async {
    final page = await _api.get(
      '/resources/$id/reviews',
      query: {'per_page': perPage},
    );
    final own = signedIn
        ? (await _api.get('/me/reviews/$id'))['data'] as Json
        : null;
    final summary = page['summary'] as Json;
    return ReviewsData(
      items: [for (final item in page['data'] as List) item as Json],
      total: summary['count'] as int,
      average: summary['average'] as num?,
      signedIn: signedIn,
      refusal: own?['refusal'] as String?,
      mine: own?['review'] as Json?,
    );
  }

  Future<void> save(String id, int rating, String comment) async =>
      _api.put('/me/reviews/$id', body: {'rating': rating, 'comment': comment});

  Future<void> remove(String id) async => _api.delete('/me/reviews/$id');
}

final reviewsRepositoryProvider = Provider<ReviewsRepository>(
  (ref) => ReviewsRepository(ref.watch(apiClientProvider)),
);

final reviewsProvider = FutureProvider.autoDispose
    .family<ReviewsData, ({String id, int perPage})>((ref, key) async {
      final user = await ref.watch(authProvider.future);
      return ref
          .watch(reviewsRepositoryProvider)
          .load(key.id, signedIn: user != null, perPage: key.perPage);
    });

String _decimal(num value) => value
    .toStringAsFixed(value == value.roundToDouble() ? 0 : 1)
    .replaceAll('.', ',');

/// Five stars, read aloud as one sentence.
class Stars extends StatelessWidget {
  const Stars(this.rating, {super.key, this.size = 18});

  final num rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${_decimal(rating)} ${S.outOfFive}',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= 5; n++)
          Icon(
            n <= rating.round() ? Icons.star : Icons.star_border,
            size: size,
            color: Tokens.tones(context).highlight,
          ),
      ],
    ),
  );
}

class ReviewsSection extends ConsumerStatefulWidget {
  const ReviewsSection(this.resourceId, {super.key});

  final String resourceId;

  @override
  ConsumerState<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<ReviewsSection> {
  int _perPage = 4;
  ReviewsData? _shown;

  @override
  Widget build(BuildContext context) {
    final key = (id: widget.resourceId, perPage: _perPage);
    // Kept while a longer list loads, so that nothing typed is lost.
    final data = _shown = ref.watch(reviewsProvider(key)).valueOrNull ?? _shown;
    // The page stays usable without its opinions.
    if (data == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Tokens.spaceLg),
        Text(
          S.reviews,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Tokens.spaceSm),
        if (data.average == null)
          const Text(S.noReview)
        else
          Wrap(
            spacing: Tokens.spaceSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Stars(data.average!, size: 24),
              Text(
                '${_decimal(data.average!)} · ${data.total} ${S.reviewsCount}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        for (final review in data.items)
          Card(
            child: ListTile(
              title: Wrap(
                spacing: Tokens.spaceSm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${review['author']}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Stars(review['rating'] as int),
                ],
              ),
              subtitle: Text('${review['comment']}'),
            ),
          ),
        if (data.total > data.items.length && _perPage < 50)
          TextButton(
            onPressed: () => setState(() => _perPage = 50),
            child: const Text(S.allReviews),
          ),
        const SizedBox(height: Tokens.spaceSm),
        if (!data.signedIn)
          const Text(S.signInToReview)
        else if (data.refusal != null)
          Text(
            data.refusal == 'review_email_not_verified'
                ? S.confirmEmailToReview
                : S.stayBeforeReview,
          )
        else
          _ReviewForm(
            resourceId: widget.resourceId,
            existing: data.mine,
            onChanged: () => ref.invalidate(reviewsProvider(key)),
          ),
      ],
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({
    required this.resourceId,
    required this.existing,
    required this.onChanged,
  });

  final String resourceId;
  final Json? existing;
  final VoidCallback onChanged;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  late int _rating = (widget.existing?['rating'] as int?) ?? 0;
  late final _comment = TextEditingController(
    text: (widget.existing?['comment'] as String?) ?? '',
  );
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String done) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      if (!mounted) return;
      _message = done;
      widget.onChanged();
    } catch (error) {
      _message = '$error';
    }
    if (mounted) setState(() => _busy = false);
  }

  void _publish() {
    final comment = _comment.text.trim();
    if (_rating == 0 || comment.length < 10) {
      setState(() => _message = S.reviewIncomplete);
      return;
    }
    _run(
      () => ref
          .read(reviewsRepositoryProvider)
          .save(widget.resourceId, _rating, comment),
      S.reviewSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          existing ? S.editReview : S.writeReview,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Row(
          children: [
            for (var n = 1; n <= 5; n++)
              IconButton(
                tooltip: '$n ${S.outOfFive}',
                isSelected: _rating == n,
                onPressed: () => setState(() => _rating = n),
                icon: Icon(
                  n <= _rating ? Icons.star : Icons.star_border,
                  color: Tokens.tones(context).highlight,
                ),
              ),
          ],
        ),
        TextField(
          controller: _comment,
          minLines: 3,
          maxLines: 6,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: S.yourComment,
            helperText: S.reviewIsPublic,
            helperMaxLines: 2,
          ),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.spaceSm),
            child: Text(_message!),
          ),
        FilledButton(
          onPressed: _busy ? null : _publish,
          child: const Text(S.publishReview),
        ),
        if (existing)
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await ref
                        .read(reviewsRepositoryProvider)
                        .remove(widget.resourceId);
                    _comment.clear();
                    _rating = 0;
                  }, S.reviewRemoved),
            child: const Text(S.deleteReview),
          ),
      ],
    );
  }
}
