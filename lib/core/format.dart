import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Dates are shown in the timezone of the establishment, not of the phone.
DateTime inZone(DateTime instant, String zone) =>
    tz.TZDateTime.from(instant, tz.getLocation(zone));

String formatDay(DateTime instant, String zone) =>
    DateFormat('EEEE d MMMM y', 'fr_FR').format(inZone(instant, zone));

String formatTime(DateTime instant, String zone) =>
    DateFormat.Hm('fr_FR').format(inZone(instant, zone));

/// "lundi 4 janvier 2027, 09:00 - 10:00", or a range of days for stays.
String formatRange(DateTime start, DateTime end, String zone) {
  final from = inZone(start, zone);
  final to = inZone(end, zone);
  if (from.hour == 0 && from.minute == 0 && to.hour == 0 && to.minute == 0) {
    return '${formatDay(start, zone)} → ${formatDay(end, zone)}';
  }
  return '${formatDay(start, zone)}, ${formatTime(start, zone)} - ${formatTime(end, zone)}';
}

/// `yyyy-MM-dd`, as the API expects calendar days.
String isoDay(DateTime day) => DateFormat('yyyy-MM-dd').format(day);

const _noDecimals = {'XOF', 'XAF', 'JPY'};

String formatPrice(int amount, String currency) {
  final digits = _noDecimals.contains(currency) ? 0 : 2;
  final value = digits == 0 ? amount : amount / 100;
  return NumberFormat.currency(
    locale: 'fr_FR',
    name: currency,
    decimalDigits: digits,
  ).format(value);
}
