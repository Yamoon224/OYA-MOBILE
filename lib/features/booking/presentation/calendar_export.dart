import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a calendar file to the device, which offers it to an agenda app.
typedef CalendarExport = Future<void> Function(String name, String ics);

final calendarExportProvider = Provider<CalendarExport>(
  (ref) => (name, ics) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(utf8.encode(ics), mimeType: 'text/calendar')],
        fileNameOverrides: ['$name.ics'],
      ),
    );
  },
);
