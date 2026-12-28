import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/booking.dart';
import 'booking_controllers.dart';

class ConfirmScreen extends ConsumerWidget {
  const ConfirmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          if (user == null)
            FilledButton(
              onPressed: () => context.push('/login?from=%2Fconfirm'),
              child: const Text(S.signIn),
            )
          else if (!user.emailVerified) ...[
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
            ActionButton(
              label: S.confirmBooking,
              onPressed: () async {
                final booking = await ref.read(draftProvider.notifier).submit();
                if (context.mounted) context.go('/bookings/${booking.id}');
              },
            ),
        ],
      ),
    );
  }
}
