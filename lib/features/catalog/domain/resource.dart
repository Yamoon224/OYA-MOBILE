class Resource {
  const Resource({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.isPeriod,
    required this.capacity,
    required this.priceAmount,
    required this.currency,
    required this.cancellationHours,
    required this.autoConfirm,
    required this.establishmentId,
    required this.establishmentName,
    required this.timezone,
    this.photoUrls = const [],
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>;
    final establishment = json['establishment'] as Map<String, dynamic>;
    final photos = json['photos'] as List<dynamic>;

    return Resource(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      description: json['description'] as String?,
      isPeriod: json['mode'] == 'period',
      capacity: json['capacity'] as int,
      priceAmount: price['amount'] as int,
      currency: price['currency'] as String,
      cancellationHours: json['cancellation_hours'] as int,
      autoConfirm: json['auto_confirm'] as bool,
      establishmentId: establishment['id'] as int,
      establishmentName: establishment['name'] as String,
      timezone: establishment['timezone'] as String,
      photoUrls: [
        for (final photo in photos)
          (photo as Map<String, dynamic>)['url'] as String,
      ],
    );
  }

  final int id;
  final String name;
  final String type;
  final String? description;
  final bool isPeriod;
  final int capacity;
  final int priceAmount;
  final String currency;
  final int cancellationHours;
  final String establishmentName;
  final String timezone;

  /// False when the establishment confirms each request by hand.
  final bool autoConfirm;
  final int establishmentId;
  final List<String> photoUrls;
}

class Slot {
  const Slot({
    required this.startsAt,
    required this.endsAt,
    required this.available,
    required this.remaining,
  });

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
    startsAt: DateTime.parse(json['starts_at'] as String),
    endsAt: DateTime.parse(json['ends_at'] as String),
    available: json['available'] as bool,
    remaining: json['remaining'] as int,
  );

  final DateTime startsAt;
  final DateTime endsAt;
  final bool available;
  final int remaining;
}
