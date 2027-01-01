import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../catalog/domain/resource.dart';
import '../../catalog/presentation/catalog_controllers.dart';
import '../domain/booking.dart';
import 'booking_controllers.dart';
import 'guest_form.dart';

class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key});

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  /// The slot that was just refused because someone else took it.
  SlotTime? _taken;

  Future<void> _submit() => _book(() async {
    final booking = await ref.read(draftProvider.notifier).submit();
    if (mounted) context.go('/bookings/${booking.id}');
  });

  Future<void> _submitAsGuest(GuestContact contact) => _book(() async {
    final booking = await ref
        .read(draftProvider.notifier)
        .submitAsGuest(contact);
    if (mounted) context.go('/guest/${booking.id}');
  });

  Future<void> _book(Future<void> Function() create) async {
    final when = ref.read(draftProvider)!.when;
    try {
      await create();
    } on ApiException catch (error) {
      if (error.code == 'slot_unavailable' && when is SlotTime && mounted) {
        setState(() => _taken = when);
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(draftProvider);
    final user = ref.watch(authProvider).valueOrNull;
    if (draft == null) {
      return Scaffold(appBar: AppBar(), body: const Empty(S.noSlot));
    }

    final resource = draft.resource;
    final when = switch (draft.when) {
      SlotTime(:final startsAt, :final endsAt) => formatRange(
        startsAt,
        endsAt,
        resource.timezone,
      ),
      Days(:final start, :final end) => '${isoDay(start)} → ${isoDay(end)}',
    };

    return Scaffold(
      appBar: AppBar(title: const Text(S.summary)),
      body: ListView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        children: [
          Text(resource.name, style: Theme.of(context).textTheme.titleLarge),
          Text(resource.establishmentName),
          Text(when),
          Text(
            '${S.price} : ${formatPrice(resource.priceAmount, resource.currency)}',
          ),
          Text(
            '${S.freeCancellation} ${resource.cancellationHours} ${S.hoursBefore}.',
          ),
          const SizedBox(height: Tokens.spaceMd),
          DropdownButtonFormField<int>(
            initialValue: draft.partySize,
            decoration: const InputDecoration(labelText: S.partySize),
            items: [
              for (var i = 1; i <= resource.capacity; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (value) =>
                ref.read(draftProvider.notifier).setPartySize(value ?? 1),
          ),
          const SizedBox(height: Tokens.spaceMd),
          if (user == null) ...[
            GuestForm(onSubmit: _submitAsGuest),
            const SizedBox(height: Tokens.spaceMd),
            const Text(S.orAccount, textAlign: TextAlign.center),
            OutlinedButton(
              onPressed: () => context.push('/login?from=%2Fconfirm'),
              child: const Text(S.signIn),
            ),
          ] else if (!user.emailVerified) ...[
            const Text(S.verifyEmail),
            ActionButton(
              label: S.resend,
              secondary: true,
              onPressed: () =>
                  ref.read(authRepositoryProvider).resendVerification(),
            ),
            ActionButton(
              label: S.verified,
              onPressed: () => ref.read(authProvider.notifier).reload(),
            ),
          ] else
            ActionButton(label: S.confirmBooking, onPressed: _submit),
          if (_taken case final taken?)
            _Alternatives(
              resource: resource,
              taken: taken,
              onChosen: (slot) {
                final size = draft.partySize;
                ref.read(draftProvider.notifier)
                  ..start(resource, slot)
                  ..setPartySize(size);
                setState(() => _taken = null);
              },
            ),
        ],
      ),
    );
  }
}

/// When a slot has just been taken, offer the closest free ones (spec 5.1).
class _Alternatives extends ConsumerWidget {
  const _Alternatives({
    required this.resource,
    required this.taken,
    required this.onChosen,
  });

  final Resource resource;
  final SlotTime taken;
  final ValueChanged<SlotTime> onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wanted = taken.startsAt;
    final day = inZone(wanted, resource.timezone);
    final query = (
      resourceId: resource.id,
      from: DateTime(day.year, day.month, day.day),
    );
    final slots = ref.watch(weekProvider(query)).valueOrNull ?? const <Slot>[];
    Duration gap(Slot slot) => slot.startsAt.difference(wanted).abs();
    final nearest =
        slots.where((s) => s.available && s.startsAt != wanted).toList()
          ..sort((a, b) => gap(a).compareTo(gap(b)));
    if (nearest.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.nearestSlots, style: Theme.of(context).textTheme.titleMedium),
        for (final slot in nearest.take(3))
          OutlinedButton(
            onPressed: () => onChosen(SlotTime(slot.startsAt, slot.endsAt)),
            child: Text(
              formatRange(slot.startsAt, slot.endsAt, resource.timezone),
            ),
          ),
      ],
    );
  }
}
