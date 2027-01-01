import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../data/transport_repository.dart';
import '../domain.dart';

final transportRepositoryProvider = Provider<TransportRepository>(
  (ref) => TransportRepository(ref.watch(apiClientProvider)),
);

/// Asks the phone where it is. Replaced in the tests, which have no sensor.
final locatorProvider = Provider<Future<Position> Function()>(
  (ref) => () async {
    if (!await geo.Geolocator.isLocationServiceEnabled()) {
      throw S.locationOff;
    }
    var permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
    }
    if (permission == geo.LocationPermission.denied ||
        permission == geo.LocationPermission.deniedForever) {
      throw S.locationRefused;
    }
    final found = await geo.Geolocator.getCurrentPosition(
      locationSettings: const geo.LocationSettings(
        accuracy: geo.LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return (latitude: found.latitude, longitude: found.longitude);
  },
);

/// Opens the dialer of the phone on a number.
final dialerProvider = Provider<Future<void> Function(String)>(
  (ref) => (phone) async {
    await launchUrl(
      Uri(scheme: 'tel', path: phone.replaceAll(RegExp('[^+0-9]'), '')),
    );
  },
);

final nearbyTaxisProvider = FutureProvider.autoDispose
    .family<List<NearbyTaxi>, Position>(
      (ref, position) =>
          ref.watch(transportRepositoryProvider).nearby(position),
    );

final faresProvider = FutureProvider.autoDispose<List<Fare>>(
  (ref) => ref.watch(transportRepositoryProvider).fares(),
);

final currentRideProvider = FutureProvider<RideSecret?>(
  (ref) => ref.watch(transportRepositoryProvider).current(),
);

final rideProvider = FutureProvider.autoDispose.family<Ride, RideSecret>(
  (ref, ride) => ref.watch(transportRepositoryProvider).follow(ride),
);
