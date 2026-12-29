import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/resource.dart';
import 'catalog_controllers.dart';
import 'resource_card.dart';
import 'search_criteria.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final criteria = ref.watch(searchCriteriaProvider);
    final resources = ref.watch(resourcesProvider);
    final query = criteria.day == null
        ? null
        : (day: criteria.day!, partySize: criteria.partySize);
    final free = query == null ? null : ref.watch(freeOnProvider(query));
    void change(SearchCriteria next) =>
        ref.read(searchCriteriaProvider.notifier).state = next;

    return Scaffold(
      appBar: const AppHeader(),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(resourcesProvider),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(Tokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ImageBanner(
                image: 'catalogue',
                title: S.searchTitle,
                text: S.searchText,
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    change(criteria.copyWith(expanded: !criteria.expanded)),
                icon: const Icon(Icons.search),
                label: Text(
                  criteria.expanded ? S.searchCollapse : S.searchExpand,
                ),
              ),
              AsyncView(
                value: resources,
                onRetry: () => ref.invalidate(resourcesProvider),
                builder: (all) {
                  final ids = free?.valueOrNull;
                  if (free != null && ids == null) {
                    return AsyncView(
                      value: free,
                      onRetry: () => ref.invalidate(freeOnProvider(query!)),
                      builder: (_) => const SizedBox.shrink(),
                    );
                  }
                  final shown = all
                      .where(
                        (r) =>
                            (ids == null || ids.contains(r.id)) &&
                            (criteria.establishment == null ||
                                r.establishmentId == criteria.establishment) &&
                            (criteria.type == null ||
                                r.type == criteria.type) &&
                            r.capacity >= criteria.partySize,
                      )
                      .toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (criteria.expanded) _Filters(all, criteria, change),
                      SectionTitle('${S.results} (${shown.length})'),
                      if (shown.isEmpty) const Empty(S.noResource),
                      for (final r in shown) ResourceCard(r),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Criteria of CL-01, offered from what the catalogue actually contains.
class _Filters extends ConsumerWidget {
  const _Filters(this.resources, this.criteria, this.change);

  final List<Resource> resources;
  final SearchCriteria criteria;
  final ValueChanged<SearchCriteria> change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final establishments = {
      for (final r in resources) r.establishmentId: r.establishmentName,
    };
    final types = {for (final r in resources) r.type};
    final largest = resources.fold(
      1,
      (m, r) => r.capacity > m ? r.capacity : m,
    );

    Future<void> pickDay() async {
      final now = ref.read(clockProvider)();
      final day = await showDatePicker(
        context: context,
        firstDate: DateTime(now.year, now.month, now.day),
        lastDate: now.add(const Duration(days: 365)),
      );
      if (day != null) change(criteria.copyWith(day: () => day));
    }

    return Padding(
      padding: const EdgeInsets.only(top: Tokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Tokens.spaceSm,
        children: [
          DropdownButtonFormField<String?>(
            initialValue: criteria.establishment,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.establishment),
            items: [
              const DropdownMenuItem(value: null, child: Text(S.all)),
              for (final e in establishments.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => change(criteria.copyWith(establishment: () => v)),
          ),
          DropdownButtonFormField<String?>(
            initialValue: criteria.type,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.type),
            items: [
              const DropdownMenuItem(value: null, child: Text(S.all)),
              for (final t in types)
                DropdownMenuItem(value: t, child: Text(typeLabel(t))),
            ],
            onChanged: (v) => change(criteria.copyWith(type: () => v)),
          ),
          DropdownButtonFormField<int>(
            initialValue: criteria.partySize,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.partySize),
            items: [
              for (var i = 1; i <= largest; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (v) => change(criteria.copyWith(partySize: v ?? 1)),
          ),
          OutlinedButton.icon(
            onPressed: pickDay,
            icon: const Icon(Icons.event),
            label: Text(
              criteria.day == null ? S.searchByDate : isoDay(criteria.day!),
            ),
          ),
          if (criteria.day != null)
            TextButton(
              onPressed: () => change(criteria.copyWith(day: () => null)),
              child: const Text(S.clearDate),
            ),
        ],
      ),
    );
  }
}
