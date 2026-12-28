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
import 'catalog_controllers.dart';

/// Home, personalised once signed in: greeting and next booking, then the catalogue.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime? _day;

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
    final free = _day == null ? null : ref.watch(freeOnProvider(_day!));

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
                    onRetry: () => ref.invalidate(freeOnProvider(_day!)),
                    builder: (_) => const SizedBox.shrink(),
                  );
                }
                final shown = ids == null
                    ? all
                    : all.where((r) => ids.contains(r.id)).toList();
                if (shown.isEmpty) return const Empty(S.noResource);
                return Column(
                  children: [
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
