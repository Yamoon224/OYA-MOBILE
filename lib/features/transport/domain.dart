/// Where the traveller is, as the phone reports it.
typedef Position = ({double latitude, double longitude});

class NearbyTaxi {
  const NearbyTaxi({
    required this.id,
    required this.driver,
    required this.vehicle,
    required this.seats,
    required this.distanceKm,
    required this.live,
  });

  factory NearbyTaxi.fromJson(Map<String, dynamic> json) => NearbyTaxi(
    id: json['id'] as String,
    driver: json['driver'] as String,
    vehicle: json['vehicle'] as String,
    seats: json['seats'] as int,
    distanceKm: (json['distance_km'] as num).toDouble(),
    live: json['live'] as bool,
  );

  final String id;
  final String driver;
  final String vehicle;
  final int seats;
  final double distanceKm;
  final bool live;
}

class Fare {
  const Fare({
    required this.id,
    required this.origin,
    required this.destination,
    required this.amount,
    required this.currency,
  });

  factory Fare.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>;
    return Fare(
      id: json['id'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      amount: price['amount'] as int,
      currency: price['currency'] as String,
    );
  }

  final String id;
  final String origin;
  final String destination;
  final int amount;
  final String currency;
}

class Ride {
  const Ride({
    required this.number,
    required this.status,
    required this.destination,
    this.amount,
    this.currency,
    this.driverName,
    this.driverPhone,
    this.vehicle,
    this.plate,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>?;
    final driver = json['driver'] as Map<String, dynamic>?;
    return Ride(
      number: json['number'] as String,
      status: json['status'] as String,
      destination: json['destination'] as String,
      amount: price?['amount'] as int?,
      currency: price?['currency'] as String?,
      driverName: driver?['name'] as String?,
      driverPhone: driver?['phone'] as String?,
      vehicle: driver?['vehicle'] as String?,
      plate: driver?['plate'] as String?,
    );
  }

  final String number;
  final String status;
  final String destination;
  final int? amount;
  final String? currency;
  final String? driverName;
  final String? driverPhone;
  final String? vehicle;
  final String? plate;

  bool get isOpen => status == 'requested' || status == 'accepted';
}
