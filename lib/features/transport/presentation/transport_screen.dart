import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../booking/data/booking_repository.dart' show newIdempotencyKey;
import '../data/transport_repository.dart';
import '../domain.dart';
import 'transport_controllers.dart';

/// From the airport to the hotel: choose a taxi nearby, it comes to you.
class TransportScreen extends ConsumerWidget {
  const TransportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const AppHeader(),
    body: AsyncView(
      value: ref.watch(currentRideProvider),
      onRetry: () => ref.invalidate(currentRideProvider),
      builder: (ride) => ride == null ? const _Search() : _Follow(ride),
    ),
  );
}

class _Search extends ConsumerStatefulWidget {
  const _Search();

  @override
  ConsumerState<_Search> createState() => _SearchState();
}

class _SearchState extends ConsumerState<_Search> {
  final _form = GlobalKey<FormState>();
  final _destination = TextEditingController();
  final _note = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  Position? _position;
  String? _taxi;
  String? _fare;
  // One key per attempt: a double tap never calls two drivers.
  String _key = newIdempotencyKey();

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).valueOrNull;
    _name.text = user?.name ?? '';
    _phone.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _destination.dispose();
    _note.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? S.required : null;

  Future<void> _locate() async {
    final position = await ref.read(locatorProvider)();
    if (mounted) setState(() => _position = position);
  }

  Future<void> _request() async {
    if (!_form.currentState!.validate()) return;
    final taxi = _taxi;
    if (taxi == null) throw S.chooseTaxi;
    try {
      await ref.read(transportRepositoryProvider).request({
        'taxi_id': taxi,
        'passenger_name': _name.text.trim(),
        'passenger_phone': _phone.text.trim(),
        'pickup_latitude': _position!.latitude,
        'pickup_longitude': _position!.longitude,
        'pickup_note': _note.text.trim().isEmpty ? null : _note.text.trim(),
        'destination': _destination.text.trim(),
        'fare_id': _fare,
      }, _key);
      ref.invalidate(currentRideProvider);
    } catch (_) {
      // The list may be out of date: this taxi has perhaps just been taken.
      _key = newIdempotencyKey();
      ref.invalidate(nearbyTaxisProvider);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Tokens.spaceMd),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Tokens.spaceSm,
          children: [
            const SectionTitle(S.taxiTitle),
            const Text(S.taxiIntro),
            ActionButton(
              label: position == null ? S.locate : S.relocate,
              onPressed: _locate,
              secondary: position != null,
              progress: true,
            ),
            if (position != null) ..._choices(position),
          ],
        ),
      ),
    );
  }

  List<Widget> _choices(Position position) {
    final fares = ref.watch(faresProvider).valueOrNull ?? const <Fare>[];

    return [
      AsyncView(
        value: ref.watch(nearbyTaxisProvider(position)),
        onRetry: () => ref.invalidate(nearbyTaxisProvider(position)),
        builder: (taxis) => taxis.isEmpty
            ? const Empty(S.noTaxi)
            : RadioGroup<String>(
                groupValue: _taxi,
                onChanged: (value) => setState(() => _taxi = value),
                child: Column(
                  children: [
                    for (final taxi in taxis)
                      Card(
                        child: RadioListTile<String>(
                          value: taxi.id,
                          title: Text('${taxi.driver} · ${taxi.vehicle}'),
                          subtitle: Text(
                            '${taxi.distanceKm} km · ${taxi.seats} ${S.seats}'
                            '${taxi.live ? ' · ${S.livePosition}' : ''}',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      if (fares.isNotEmpty)
        DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: const InputDecoration(labelText: S.fare),
          items: [
            for (final fare in fares)
              DropdownMenuItem(
                value: fare.id,
                child: Text(
                  '${fare.destination} : ${formatPrice(fare.amount, fare.currency)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) {
            _fare = id;
            _destination.text = fares
                .firstWhere((fare) => fare.id == id)
                .destination;
          },
        ),
      TextFormField(
        controller: _destination,
        decoration: const InputDecoration(labelText: S.destination),
        validator: _required,
      ),
      TextFormField(
        controller: _note,
        decoration: const InputDecoration(labelText: S.pickupNote),
      ),
      TextFormField(
        controller: _name,
        decoration: const InputDecoration(labelText: S.name),
        textCapitalization: TextCapitalization.words,
        validator: _required,
      ),
      TextFormField(
        controller: _phone,
        decoration: const InputDecoration(labelText: S.guestPhone),
        keyboardType: TextInputType.phone,
        validator: _required,
      ),
      const Text(S.taxiShare),
      ActionButton(label: S.requestTaxi, onPressed: _request, progress: true),
    ];
  }
}

class _Follow extends ConsumerStatefulWidget {
  const _Follow(this.ride);

  final RideSecret ride;

  @override
  ConsumerState<_Follow> createState() => _FollowState();
}

class _FollowState extends ConsumerState<_Follow> {
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      final ride = ref.read(rideProvider(widget.ride)).valueOrNull;
      if (ride?.isOpen ?? true) ref.invalidate(rideProvider(widget.ride));
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _done() async {
    await ref.read(transportRepositoryProvider).forget();
    ref.invalidate(currentRideProvider);
  }

  @override
  Widget build(BuildContext context) => AsyncView(
    value: ref.watch(rideProvider(widget.ride)),
    onRetry: () => ref.invalidate(rideProvider(widget.ride)),
    builder: (ride) => ListView(
      padding: const EdgeInsets.all(Tokens.spaceMd),
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            S.rideStatus[ride.status] ?? ride.status,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        Text('${ride.number} · ${ride.destination}'),
        if (ride.amount != null)
          Text(formatPrice(ride.amount!, ride.currency!)),
        if (ride.driverName != null) ...[
          const SizedBox(height: Tokens.spaceSm),
          Text(
            ride.driverName!,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text('${ride.vehicle} · ${ride.plate}'),
        ],
        const SizedBox(height: Tokens.spaceMd),
        if (ride.isOpen) ...[
          if (ride.driverPhone case final phone?)
            ActionButton(
              label: '${S.callDriver} ${ride.driverName}',
              onPressed: () => ref.read(dialerProvider)(phone),
            ),
          ActionButton(
            label: S.cancelRide,
            secondary: true,
            onPressed: () async {
              await ref.read(transportRepositoryProvider).cancel(widget.ride);
              ref.invalidate(rideProvider(widget.ride));
            },
          ),
        ] else
          ActionButton(label: S.anotherTaxi, onPressed: _done),
      ],
    ),
  );
}
