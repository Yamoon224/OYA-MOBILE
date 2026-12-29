import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../booking/presentation/booking_controllers.dart';
import '../domain/resource.dart';
import 'catalog_controllers.dart';
import 'resource_card.dart';
import 'search_criteria.dart';

/// Home, in the order of the site: search, types, resources, places, questions.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;

    void search(SearchCriteria criteria) {
      ref.read(searchCriteriaProvider.notifier).state = criteria;
      context.go('/search');
    }

    return Scaffold(
      appBar: const AppHeader(),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(resourcesProvider);
          ref.invalidate(myBookingsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Tokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user != null) ...[
                Text(
                  '${S.hello} ${user.name}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const _NextBooking(),
              ],
              ImageBanner(
                image: 'hero',
                title: S.heroTitle,
                text: S.heroText,
                child: FilledButton.tonalIcon(
                  onPressed: () => search(const SearchCriteria(expanded: true)),
                  icon: const Icon(Icons.search),
                  label: const Text(S.searchExpand),
                ),
              ),
              AsyncView(
                value: ref.watch(resourcesProvider),
                onRetry: () => ref.invalidate(resourcesProvider),
                builder: (all) => _Catalogue(all, search),
              ),
              const SectionTitle(S.how),
              for (final (index, (title, text)) in S.steps.indexed)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text(title),
                    subtitle: Text(text),
                  ),
                ),
              const SectionTitle(S.faqTitle),
              for (final (question, answer) in S.faq)
                Card(
                  child: ExpansionTile(
                    title: Text(question),
                    shape: const Border(),
                    childrenPadding: const EdgeInsets.all(Tokens.spaceMd),
                    children: [Text(answer)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Catalogue extends StatelessWidget {
  const _Catalogue(this.all, this.search);

  final List<Resource> all;
  final void Function(SearchCriteria) search;

  @override
  Widget build(BuildContext context) {
    if (all.isEmpty) return const Empty(S.noResource);
    final types = {for (final r in all) r.type};
    final places = {
      for (final r in all) r.establishmentId: r.establishmentName,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(S.categories),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Tokens.spaceSm,
          crossAxisSpacing: Tokens.spaceSm,
          childAspectRatio: 4 / 3,
          children: [
            for (final type in types)
              _Tile(
                title: typeLabel(type),
                count: all.where((r) => r.type == type).length,
                photo: all
                    .where((r) => r.type == type && r.photoUrls.isNotEmpty)
                    .firstOrNull
                    ?.photoUrls
                    .first,
                onTap: () => search(SearchCriteria(type: type)),
              ),
          ],
        ),
        const SectionTitle(S.featured),
        for (final r in all.take(4)) ResourceCard(r),
        const SectionTitle(S.places),
        for (final place in places.entries)
          Card(
            child: ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(place.value),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => search(SearchCriteria(establishment: place.key)),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.count,
    required this.photo,
    required this.onTap,
  });

  final String title;
  final int count;
  final String? photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(Tokens.radiusLg),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF222222)),
        if (photo != null) Photo(photo, name: title),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.center,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text('$count', style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(onTap: onTap),
        ),
      ],
    ),
  );
}

class _NextBooking extends ConsumerWidget {
  const _NextBooking();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(myBookingsProvider).valueOrNull;
    final now = ref.watch(clockProvider)();
    final upcoming =
        (list?.bookings ?? []).where((b) => b.isUpcoming(now)).toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final next = upcoming.first;

    return Card(
      child: ListTile(
        title: const Text(S.nextBooking),
        subtitle: Text(
          '${next.resourceName}\n${formatRange(next.startsAt, next.endsAt, next.timezone)}',
        ),
        isThreeLine: true,
        onTap: () => context.push('/bookings/${next.id}'),
      ),
    );
  }
}
