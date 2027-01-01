import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../catalog/domain/resource.dart';
import '../../catalog/presentation/catalog_controllers.dart';
import '../data/booking_repository.dart';
import '../domain/booking.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(apiClientProvider)),
);

final myBookingsProvider = FutureProvider<BookingList>((ref) async {
  final user = await ref.watch(authProvider.future);
  if (user == null) return const BookingList([]);
  return ref.watch(bookingRepositoryProvider).mine();
});

final bookingProvider = FutureProvider.autoDispose.family<Booking, String>((
  ref,
  id,
) async {
  final list = await ref.watch(myBookingsProvider.future);
  if (list.fromCache) return list.bookings.firstWhere((b) => b.id == id);
  return ref.watch(bookingRepositoryProvider).find(id);
});

final guestBookingsProvider = FutureProvider<List<Booking>>(
  (ref) => ref.watch(bookingRepositoryProvider).guestBookings(),
);

final guestBookingProvider = FutureProvider.autoDispose.family<Booking, String>(
  (ref, id) async => (await ref.watch(
    guestBookingsProvider.future,
  )).firstWhere((booking) => booking.id == id),
);

/// The booking being prepared. It keeps its key while the user retries.
class Draft {
  const Draft({
    required this.resource,
    required this.when,
    required this.idempotencyKey,
    this.partySize = 1,
  });

  final Resource resource;
  final When when;
  final String idempotencyKey;
  final int partySize;
}

class DraftController extends Notifier<Draft?> {
  @override
  Draft? build() => null;

  void start(Resource resource, When when) => state = Draft(
    resource: resource,
    when: when,
    idempotencyKey: newIdempotencyKey(),
  );

  void setPartySize(int size) {
    final draft = state;
    if (draft == null) return;
    // Another party size is another request: it needs another key.
    state = Draft(
      resource: draft.resource,
      when: draft.when,
      idempotencyKey: newIdempotencyKey(),
      partySize: size,
    );
  }

  Future<Booking> submitAsGuest(GuestContact contact) async {
    final draft = state!;
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .createAsGuest(
            resourceId: draft.resource.id,
            partySize: draft.partySize,
            when: draft.when,
            idempotencyKey: draft.idempotencyKey,
            contact: contact,
          );
      ref.invalidate(guestBookingsProvider);
      return booking;
    } finally {
      ref.invalidate(weekProvider);
    }
  }

  Future<Booking> submit() async {
    final draft = state!;
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .create(
            resourceId: draft.resource.id,
            partySize: draft.partySize,
            when: draft.when,
            idempotencyKey: draft.idempotencyKey,
          );
      ref.invalidate(myBookingsProvider);
      return booking;
    } finally {
      ref.invalidate(weekProvider);
    }
  }
}

final draftProvider = NotifierProvider<DraftController, Draft?>(
  DraftController.new,
);
