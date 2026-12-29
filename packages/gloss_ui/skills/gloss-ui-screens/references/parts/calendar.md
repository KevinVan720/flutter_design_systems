# Inline calendar: `GlossCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`GlossDatePicker`](date-picker.md) for a date in a form.

## How it is made

`GlossCalendar(…)`

- `required DateTime firstDate`: First day available.
- `required DateTime lastDate`: Last day available.
- `required ValueChanged<DateTime>? onDateChanged`: Receives the chosen day.
- `DateTime? selectedDate`: Day marked on the grid.
- `DateTime? currentDate`: Today; null: the clock's.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; null: all between the bounds.
- `bool autofocus = false`: Whether it takes the focus once built.

`GlossCalendar.range(…)`: A calendar choosing a span of days: a first press its start, a second its end. Also takes `required ValueChanged<GlossDateRange>? onRangeChanged`, `GlossDateRange? selectedRange`, `int months = 1`, `List<RawNamedDateRange> namedRanges = const []`. Without `onDateChanged`, `selectedDate`.

## Its pieces

`GlossDateRange(…)`

- `required DateTime start`: The first day.
- `required DateTime end`: The last day.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          GlossCalendar(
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
