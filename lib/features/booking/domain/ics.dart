import 'booking.dart';

String _stamp(DateTime instant) =>
    '${instant.toUtc().toIso8601String().split('.').first.replaceAll(RegExp('[-:Z]'), '')}Z';

String _escape(String text) => text
    .replaceAllMapped(RegExp(r'[\\;,]'), (m) => '\\${m[0]}')
    .replaceAll(RegExp(r'\r?\n'), r'\n');

/// Calendar file understood by device agendas (CL-11).
String toIcs(Booking booking, DateTime now) => [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//Reservation//FR',
  'BEGIN:VEVENT',
  'UID:${booking.number}@reservation',
  'DTSTAMP:${_stamp(now)}',
  'DTSTART:${_stamp(booking.startsAt)}',
  'DTEND:${_stamp(booking.endsAt)}',
  'SUMMARY:${_escape('${booking.resourceName} (${booking.number})')}',
  'END:VEVENT',
  'END:VCALENDAR',
  '',
].join('\r\n');
