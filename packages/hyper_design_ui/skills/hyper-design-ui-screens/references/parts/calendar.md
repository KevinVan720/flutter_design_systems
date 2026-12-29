# Inline calendar: `HyperCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`HyperDatePicker`](date-picker.md) for a date in a form.

## How it is made

`HyperCalendar(…)`

- `required DateTime firstDate`: The earliest day that can be chosen.
- `required DateTime lastDate`: The latest day that can be chosen.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the chosen day. Null disables the calendar.
- `DateTime? selectedDate`: The chosen day.
- `DateTime? currentDate`: The day marked as today. Null uses the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Decides which days can be chosen.
- `bool autofocus = false`: Whether the calendar takes the focus when it appears.

`HyperCalendar.range(…)`: A month to choose a span of days from: one press on its first day, one on its last. Also takes `required ValueChanged<HyperDateRange>? onRangeChanged`, `HyperDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`HyperDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:hyper_design_ui/hyper_design_ui.dart';

class PickDay extends StatefulWidget {
  const PickDay({super.key});
  @override
  State<PickDay> createState() => _PickDayState();
}

class _PickDayState extends State<PickDay> {
  var day = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HyperCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            selectedDate: day,
            onDateChanged: (next) => setState(() => day = next),
          ),
          const SizedBox(height: 12),
          Text(
            'Selected: ${RawWidgetsLocalizations.of(context).formatMediumDate(day)}',
          ),
        ],
      ),
    ),
  );
}
```
