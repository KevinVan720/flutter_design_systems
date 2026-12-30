# Inline calendar: `StreamlineCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`StreamlineDatePicker`](date-picker.md) for a date in a form.

## How it is made

`StreamlineCalendar(…)`

- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `required ValueChanged<DateTime>? onDateChanged`: Called with the day chosen; null disables the calendar.
- `DateTime? selectedDate`: The chosen day, a key latched into its seat.
- `DateTime? currentDate`: Today, with a lamp under its number; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `bool autofocus = false`: Whether it takes focus when it appears.

`StreamlineCalendar.range(…)`: A calendar to choose a range of days, with `months` months side by side. Also takes `required ValueChanged<StreamlineDateRange>? onRangeChanged`, `StreamlineDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`StreamlineDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineCalendar(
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
