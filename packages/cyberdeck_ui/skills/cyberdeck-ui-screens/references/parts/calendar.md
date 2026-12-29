# Inline calendar: `CyberdeckCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`CyberdeckDatePicker`](date-picker.md) for a date in a form.

## How it is made

`CyberdeckCalendar(…)`

- `required DateTime firstDate`: Earliest selectable date.
- `required DateTime lastDate`: Latest selectable date.
- `DateTime? selectedDate`: Initially selected single date.
- `RawDateRange? selectedRange`: Initially selected date range (when `mode` is `RawCalendarMode.range`).
- `RawCalendarMode mode = RawCalendarMode.single`: Selection mode (`single`, `range`, or `multi`).
- `RawCalendarController? controller`: Optional external calendar controller.
- `DateTime? currentDate`: The day marked as today without a `controller`; the device's when null.
- `List<RawNamedDateRange> namedRanges = const []`: Ranges to choose by their names, such as "Last 7 days", beside the month or in a row over it, the one with the days chosen marked, where `mode` is `RawCalendarMode.range`.
- `ValueChanged<DateTime>? onChanged`: Called when a single day is selected.
- `ValueChanged<RawDateRange?>? onRangeChanged`: Called when the selected range updates.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  final schedule = RawCalendarController(
    firstDate: DateTime(2026, 11),
    lastDate: DateTime(2026, 12, 31),
    currentDate: DateTime(2026, 11, 12),
    selectedDate: DateTime(2026, 11, 12),
  );
  @override
  void dispose() {
    schedule.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckCalendar(
            controller: schedule,
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: schedule,
            builder: (context, _) {
              final day = schedule.selectedDate;
              return Text(
                day == null
                    ? 'Choose a day'
                    : 'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
              );
            },
          ),
        ],
      ),
    ),
  );
}
```
