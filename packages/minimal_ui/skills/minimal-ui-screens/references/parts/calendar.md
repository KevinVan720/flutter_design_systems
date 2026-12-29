# Inline calendar: `MinimalCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) for a date in a form.

## How it is made

`MinimalCalendar(…)`

- `required DateTime firstDate`: First day available.
- `required DateTime lastDate`: Last day available.
- `DateTime? value`: Day marked on the grid.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? currentDate`: The day marked as today (a bar under its figure); the device's unstated.
- `int months = 1`: How many months it shows: side by side where they fit, a 32 px gutter between them, stacked in a narrow column.
- `int? firstWeekday`: The weekday a week starts on (`DateTime.monday` … `DateTime.sunday`); null takes the locale's (`MinimalLocalizations.firstDayOfWeek`: Sunday in English).
- `bool Function(DateTime)? selectable`: Which days can be chosen, beside the bounds; null for all.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalCalendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            currentDate: DateTime(2026, 11, 12),
            value: day,
            onChanged: (next) => setState(() => day = next),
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
