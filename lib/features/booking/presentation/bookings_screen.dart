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
import '../domain/booking.dart';
import 'booking_controllers.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: const AppHeader(),
      body: user == null
          ? ListView(
              padding: const EdgeInsets.all(Tokens.spaceMd),
              children: [
                Center(
                  child: FilledButton(
                    onPressed: () => context.push('/login?from=%2Fbookings'),
                    child: const Text(S.signIn),
                  ),
                ),
                const _GuestBookings(),
              ],
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(myBookingsProvider.future),
              child: AsyncView(
                value: ref.watch(myBookingsProvider),
                onRetry: () => ref.invalidate(myBookingsProvider),
                builder: (list) {
                  final now = ref.watch(clockProvider)();
                  final upcoming =
                      list.bookings.where((b) => b.isUpcoming(now)).toList()
                        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
                  final past =
                      list.bookings.where((b) => !b.isUpcoming(now)).toList()
                        ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

                  return ListView(
                    padding: const EdgeInsets.all(Tokens.spaceMd),
                    children: [
                      const SectionTitle(S.myBookings),
                      if (list.fromCache) const FormMessage(S.offlineCopy),
                      if (list.bookings.isEmpty) const Empty(S.noBooking),
                      for (final (title, items) in [
                        (S.upcoming, upcoming),
                        (S.past, past),
                      ])
                        if (items.isNotEmpty) ...[
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          for (final booking in items) _Item(booking),
                        ],
                      // Made on this device before signing in.
                      const _GuestBookings(),
                    ],
                  );
                },
              ),
            ),
    );
  }
}

class _GuestBookings extends ConsumerWidget {
  const _GuestBookings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(guestBookingsProvider);
    if (bookings.hasError) {
      return TextButton(
        onPressed: () => ref.invalidate(guestBookingsProvider),
        child: const Text(S.guestRetry),
      );
    }
    final items = bookings.valueOrNull ?? const <Booking>[];
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Tokens.spaceMd),
        Text(S.guestList, style: Theme.of(context).textTheme.titleMedium),
        for (final booking in items) _Item(booking, guest: true),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.booking, {this.guest = false});

  final Booking booking;
  final bool guest;

  @override
  Widget build(BuildContext context) {
    final tones = Tokens.tones(context);
    final color = switch (booking.status) {
      'confirmed' => tones.success,
      'pending' => tones.highlight,
      'completed' => tones.info,
      _ => Theme.of(context).colorScheme.error,
    };

    return Card(
      child: ListTile(
        title: Text(
          booking.resourceName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          formatRange(booking.startsAt, booking.endsAt, booking.timezone),
        ),
        trailing: Pill(S.status[booking.status] ?? booking.status, color),
        onTap: () =>
            context.push('/${guest ? 'guest' : 'bookings'}/${booking.id}'),
      ),
    );
  }
}
