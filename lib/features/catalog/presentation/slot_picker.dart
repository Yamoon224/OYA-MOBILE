import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../booking/domain/booking.dart';
import '../domain/resource.dart';
import 'catalog_controllers.dart';

/// Lets the user choose a free slot, or a range of days for stays.
class SlotPicker extends ConsumerStatefulWidget {
  const SlotPicker({super.key, required this.resource, required this.onChosen});

  final Resource resource;
  final void Function(When when) onChosen;

  @override
  ConsumerState<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends ConsumerState<SlotPicker> {
  DateTime? _from;

  DateTime get _today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDays() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: _today,
      lastDate: _today.add(const Duration(days: 365)),
    );
    if (range != null && range.end.isAfter(range.start)) {
      widget.onChosen(Days(range.start, range.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.resource.isPeriod) {
      return FilledButton.icon(
        onPressed: _pickDays,
        icon: const Icon(Icons.date_range),
        label: const Text(S.chooseDays),
      );
    }

    final from = _from ?? _today;
    final query = (resourceId: widget.resource.id, from: from);
    final zone = widget.resource.timezone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: S.previousWeek,
              onPressed: from.isAfter(_today)
                  ? () => setState(
                      () =>
                          _from = DateTime(from.year, from.month, from.day - 7),
                    )
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            const Expanded(
              child: Text(S.chooseSlot, textAlign: TextAlign.center),
            ),
            IconButton(
              tooltip: S.nextWeek,
              onPressed: () => setState(
                () => _from = DateTime(from.year, from.month, from.day + 7),
              ),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        AsyncView(
          value: ref.watch(weekProvider(query)),
          onRetry: () => ref.invalidate(weekProvider(query)),
          builder: (slots) {
            if (slots.isEmpty) return const Empty(S.noSlot);
            final days = <String, List<Slot>>{};
            for (final slot in slots) {
              days
                  .putIfAbsent(formatDay(slot.startsAt, zone), () => [])
                  .add(slot);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final day in days.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: Tokens.spaceMd,
                      bottom: Tokens.spaceSm,
                    ),
                    child: Text(
                      day.key,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Wrap(
                    spacing: Tokens.spaceSm,
                    runSpacing: Tokens.spaceSm,
                    children: [
                      for (final slot in day.value)
                        OutlinedButton(
                          onPressed: slot.available
                              ? () => widget.onChosen(
                                  SlotTime(slot.startsAt, slot.endsAt),
                                )
                              : null,
                          child: Text(
                            slot.available
                                ? formatTime(slot.startsAt, zone)
                                : '${formatTime(slot.startsAt, zone)} ${S.full}',
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
