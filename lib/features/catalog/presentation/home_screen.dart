import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../booking/presentation/booking_controllers.dart';
import '../domain/resource.dart';
import 'catalog_controllers.dart';

/// Home, personalised once signed in: greeting and next booking, then the catalogue.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _day;
  int? _establishment;
  String? _type;
  int _partySize = 1;

  Future<void> _pickDay() async {
    final now = ref.read(clockProvider)();
    final day = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day != null) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).valueOrNull;
    final resources = ref.watch(resourcesProvider);
    final query = _day == null ? null : (day: _day!, partySize: _partySize);
    final free = query == null ? null : ref.watch(freeOnProvider(query));

    return Scaffold(
      appBar: AppBar(title: const Text(S.appName)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(resourcesProvider);
          ref.invalidate(myBookingsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(Tokens.spaceMd),
          children: [
            if (user != null) ...[
              Text(
                '${S.hello} ${user.name}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const _NextBooking(),
              const SizedBox(height: Tokens.spaceMd),
            ],
            OutlinedButton.icon(
              onPressed: _pickDay,
              icon: const Icon(Icons.event),
              label: Text(_day == null ? S.searchByDate : isoDay(_day!)),
            ),
            if (_day != null)
              TextButton(
                onPressed: () => setState(() => _day = null),
                child: const Text(S.clearDate),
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
                          (_establishment == null ||
                              r.establishmentId == _establishment) &&
                          (_type == null || r.type == _type) &&
                          r.capacity >= _partySize,
                    )
                    .toList();
                return Column(
                  children: [
                    _Filters(
                      resources: all,
                      establishment: _establishment,
                      type: _type,
                      partySize: _partySize,
                      onEstablishment: (v) =>
                          setState(() => _establishment = v),
                      onType: (v) => setState(() => _type = v),
                      onPartySize: (v) => setState(() => _partySize = v),
                    ),
                    if (shown.isEmpty) const Empty(S.noResource),
                    for (final r in shown)
                      Card(
                        child: ListTile(
                          title: Text(r.name),
                          subtitle: Text(
                            '${r.establishmentName}\n${r.capacity} ${S.people} · ${formatPrice(r.priceAmount, r.currency)}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/resources/${r.id}'),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Criteria of CL-01, offered from what the catalogue actually contains.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.resources,
    required this.establishment,
    required this.type,
    required this.partySize,
    required this.onEstablishment,
    required this.onType,
    required this.onPartySize,
  });

  final List<Resource> resources;
  final int? establishment;
  final String? type;
  final int partySize;
  final ValueChanged<int?> onEstablishment;
  final ValueChanged<String?> onType;
  final ValueChanged<int> onPartySize;

  @override
  Widget build(BuildContext context) {
    final establishments = {
      for (final r in resources) r.establishmentId: r.establishmentName,
    };
    final types = {for (final r in resources) r.type};
    final largest = resources.fold(
      1,
      (m, r) => r.capacity > m ? r.capacity : m,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Tokens.spaceSm),
      child: Column(
        spacing: Tokens.spaceSm,
        children: [
          DropdownButtonFormField<int?>(
            initialValue: establishment,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.establishment),
            items: [
              const DropdownMenuItem(value: null, child: Text(S.all)),
              for (final e in establishments.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: onEstablishment,
          ),
          DropdownButtonFormField<String?>(
            initialValue: type,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.type),
            items: [
              const DropdownMenuItem(value: null, child: Text(S.all)),
              for (final t in types) DropdownMenuItem(value: t, child: Text(t)),
            ],
            onChanged: onType,
          ),
          DropdownButtonFormField<int>(
            initialValue: partySize,
            isExpanded: true,
            decoration: const InputDecoration(labelText: S.partySize),
            items: [
              for (var i = 1; i <= largest; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (v) => onPartySize(v ?? 1),
          ),
        ],
      ),
    );
  }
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
