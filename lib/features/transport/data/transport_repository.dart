import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../domain.dart';

/// The identifier of a ride and the secret that manages it.
typedef RideSecret = ({String id, String token});

class TransportRepository {
  TransportRepository(this._api);

  /// The ride in progress, kept so that closing the app does not lose the driver.
  static const rideKey = 'taxi_ride';

  final ApiClient _api;

  Future<List<NearbyTaxi>> nearby(Position position) async {
    final json = await _api.get(
      '/transport/taxis',
      query: {'latitude': position.latitude, 'longitude': position.longitude},
    );
    return [
      for (final item in json['data'] as List)
        NearbyTaxi.fromJson(item as Json),
    ];
  }

  Future<List<Fare>> fares() async {
    final json = await _api.get('/transport/fares');
    return [
      for (final item in json['data'] as List) Fare.fromJson(item as Json),
    ];
  }

  Future<RideSecret> request(Json body, String idempotencyKey) async {
    final json = await _api.post(
      '/transport/rides',
      body: body,
      headers: {'Idempotency-Key': idempotencyKey},
    );
    final ride = (
      id: (json['data'] as Json)['id'] as String,
      token: json['access_token'] as String,
    );
    await _api.store.write(
      rideKey,
      jsonEncode({'id': ride.id, 'token': ride.token}),
    );
    return ride;
  }

  Future<RideSecret?> current() async {
    final saved = await _api.store.read(rideKey);
    if (saved == null) return null;
    final json = jsonDecode(saved) as Json;
    return (id: json['id'] as String, token: json['token'] as String);
  }

  Future<void> forget() => _api.store.delete(rideKey);

  Future<Ride> follow(RideSecret ride) async {
    final id = ride.id;
    final json = await _api.get(
      '/transport/rides/$id',
      headers: {'X-Ride-Token': ride.token},
    );
    return Ride.fromJson(json['data'] as Json);
  }

  Future<void> cancel(RideSecret ride) async {
    final id = ride.id;
    await _api.post(
      '/transport/rides/$id/cancel',
      headers: {'X-Ride-Token': ride.token},
    );
  }
}
