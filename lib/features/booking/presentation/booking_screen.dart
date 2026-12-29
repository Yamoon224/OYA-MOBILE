import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../catalog/presentation/catalog_controllers.dart';
import '../../catalog/presentation/slot_picker.dart';
import '../domain/booking.dart';
import '../domain/ics.dart';
import 'calendar_export.dart';
import 'booking_controllers.dart';

/// One booking: details, move, cancel. The server decides what is still allowed.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  bool _moving = false;
  String? _error;

  void _refresh() {
    ref.invalidate(myBookingsProvider);
    ref.invalidate(bookingProvider(widget.id));
  }

  Future<void> _cancel() async {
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
    await ref.read(bookingRepositoryProvider).cancel(widget.id);
    _refresh();
  }

  Future<void> _move(When when) async {
    setState(() => _error = null);
    try {
      await ref.read(bookingRepositoryProvider).reschedule(widget.id, when);
      _refresh();
      if (mounted) setState(() => _moving = false);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: AsyncView(
      value: ref.watch(bookingProvider(widget.id)),
      onRetry: _refresh,
      builder: (booking) {
        final offline =
            ref.watch(myBookingsProvider).valueOrNull?.fromCache ?? false;
        final editable =
            !offline && booking.isUpcoming(ref.watch(clockProvider)());

        // CL-09: moving online is only offered for automatic confirmation.
        final movable =
            editable &&
            (ref
                    .watch(resourceProvider(booking.resourceId))
                    .valueOrNull
                    ?.autoConfirm ??
                false);

        return ListView(
          padding: const EdgeInsets.all(Tokens.spaceMd),
          children: [
            if (offline) const FormMessage(S.offlineCopy),
            Text(
              booking.resourceName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              S.status[booking.status] ?? booking.status,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              formatRange(booking.startsAt, booking.endsAt, booking.timezone),
            ),
            Text(
              '${booking.partySize} ${S.people} · ${formatPrice(booking.priceAmount, booking.currency)}',
            ),
            SelectableText('${S.reference} : ${booking.number}'),
            if (editable) ...[
              const SizedBox(height: Tokens.spaceMd),
              ActionButton(
                label: S.addToCalendar,
                onPressed: () => ref.read(calendarExportProvider)(
                  booking.number,
                  toIcs(booking, ref.read(clockProvider)()),
                ),
                secondary: true,
              ),
              if (movable)
                OutlinedButton(
                  onPressed: () => setState(() => _moving = !_moving),
                  child: const Text(S.reschedule),
                ),
              if (movable && _moving) ...[
                FormMessage(_error),
                AsyncView(
                  value: ref.watch(resourceProvider(booking.resourceId)),
                  onRetry: () =>
                      ref.invalidate(resourceProvider(booking.resourceId)),
                  builder: (resource) =>
                      SlotPicker(resource: resource, onChosen: _move),
                ),
              ],
              ActionButton(
                label: S.cancelBooking,
                onPressed: _cancel,
                secondary: true,
              ),
            ],
          ],
        );
      },
    ),
  );
}
