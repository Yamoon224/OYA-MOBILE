import '../../../core/config.dart';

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
    this.views = const [],
    this.durationMinutes = 0,
    this.address,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    final price = json['price'] as Map<String, dynamic>;
    final establishment = json['establishment'] as Map<String, dynamic>;
    final photos = json['photos'] as List<dynamic>;

    return Resource(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      description: json['description'] as String?,
      isPeriod: json['mode'] == 'period',
      capacity: json['capacity'] as int,
      priceAmount: price['amount'] as int,
      currency: price['currency'] as String,
      cancellationHours: json['cancellation_hours'] as int,
      autoConfirm: json['auto_confirm'] as bool,
      establishmentId: establishment['id'] as String,
      establishmentName: establishment['name'] as String,
      timezone: establishment['timezone'] as String,
      photoUrls: [
        for (final photo in photos)
          mediaUrl((photo as Map<String, dynamic>)['url'] as String),
      ],
      views: [
        for (final view in (json['views'] as List<dynamic>?) ?? const [])
          ResourceView.fromJson(view as Map<String, dynamic>),
      ],
      durationMinutes: (json['duration_minutes'] as int?) ?? 0,
      address: establishment['address'] as String?,
    );
  }

  final String id;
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
  final String establishmentId;
  final List<String> photoUrls;

  /// 360 degree panoramas and 3D models.
  final List<ResourceView> views;
  final int durationMinutes;
  final String? address;
}

class ResourceView {
  const ResourceView({required this.isModel, required this.url, this.label});

  factory ResourceView.fromJson(Map<String, dynamic> json) => ResourceView(
    isModel: json['kind'] == 'model',
    url: mediaUrl(json['url'] as String),
    label: json['label'] as String?,
  );

  final bool isModel;
  final String url;
  final String? label;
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
