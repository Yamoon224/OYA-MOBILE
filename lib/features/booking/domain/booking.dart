import '../../../core/format.dart';

/// What was chosen: a slot of a day, or a stay of several days.
sealed class When {
  const When();

  Map<String, dynamic> toJson();
}

class SlotTime extends When {
  const SlotTime(this.startsAt, this.endsAt);

  final DateTime startsAt;
  final DateTime endsAt;

  @override
  Map<String, dynamic> toJson() => {
    // To the second with an offset: the only form the API accepts.
    'starts_at': '${startsAt.toUtc().toIso8601String().split('.').first}+00:00',
  };
}

class Days extends When {
  const Days(this.start, this.end);

  final DateTime start;

  /// Departure day, not occupied.
  final DateTime end;

  @override
  Map<String, dynamic> toJson() => {
    'start_date': isoDay(start),
    'end_date': isoDay(end),
  };
}

/// What is asked of someone who books without an account.
class GuestContact {
  const GuestContact({
    required this.name,
    required this.email,
    required this.phone,
  });

  final String name;
  final String email;
  final String phone;
}

class Booking {
  const Booking({
    required this.id,
    required this.number,
    required this.status,
    required this.resourceId,
    required this.resourceName,
    required this.timezone,
    required this.startsAt,
    required this.endsAt,
    required this.partySize,
    required this.priceAmount,
    required this.currency,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final resource = json['resource'] as Map<String, dynamic>;
    final price = json['price'] as Map<String, dynamic>;

    return Booking(
      id: json['id'] as String,
      number: json['number'] as String,
      status: json['status'] as String,
      resourceId: resource['id'] as String,
      resourceName: resource['name'] as String,
      timezone: json['timezone'] as String,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      partySize: json['party_size'] as int,
      priceAmount: price['amount'] as int,
      currency: price['currency'] as String,
    );
  }

  final String id;
  final String number;
  final String status;
  final String resourceId;
  final String resourceName;
  final String timezone;
  final DateTime startsAt;
  final DateTime endsAt;
  final int partySize;
  final int priceAmount;
  final String currency;

  bool isUpcoming(DateTime now) =>
      (status == 'pending' || status == 'confirmed') && endsAt.isAfter(now);
}
