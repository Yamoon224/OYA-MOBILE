import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/ics.dart';
import 'booking_controllers.dart';
import 'calendar_export.dart';

/// A booking made without an account, on this device: details and cancellation.
class GuestBookingScreen extends ConsumerWidget {
  const GuestBookingScreen({super.key, required this.id});

  final String id;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(S.cancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.cancelBooking),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(bookingRepositoryProvider).cancelGuest(id);
    ref.invalidate(guestBookingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(),
    body: AsyncView(
      value: ref.watch(guestBookingProvider(id)),
      onRetry: () => ref.invalidate(guestBookingsProvider),
      builder: (booking) => ListView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        children: [
          Text(
            booking.resourceName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            S.status[booking.status] ?? booking.status,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(formatRange(booking.startsAt, booking.endsAt, booking.timezone)),
          Text(
            '${booking.partySize} ${S.people} · ${formatPrice(booking.priceAmount, booking.currency)}',
          ),
          SelectableText('${S.reference} : ${booking.number}'),
          if (booking.isUpcoming(ref.watch(clockProvider)())) ...[
            const SizedBox(height: Tokens.spaceMd),
            const Text(S.guestKeep),
            ActionButton(
              label: S.addToCalendar,
              onPressed: () => ref.read(calendarExportProvider)(
                booking.number,
                toIcs(booking, ref.read(clockProvider)()),
              ),
              secondary: true,
            ),
            ActionButton(
              label: S.cancelBooking,
              onPressed: () => _cancel(context, ref),
              secondary: true,
            ),
          ],
        ],
      ),
    ),
  );
}
