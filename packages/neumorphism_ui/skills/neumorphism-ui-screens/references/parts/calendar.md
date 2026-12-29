# Inline calendar: `NeumorphicCalendar`

An inline calendar keeps a month on the page, where people choose a day.

**Use it** when people look at the days again and again, such as beside a schedule.

**Use instead:**

- [`NeumorphicDatePicker`](date-picker.md) for a date in a form.

## How it is made

`NeumorphicCalendar(…)`

- `RawCalendarController? controller`: Owns the date limits, visible month and selected day.
- `DateTime? firstDate`: The earliest day it offers, without a `controller`.
- `DateTime? lastDate`: The latest day it offers, without a `controller`.
- `DateTime? initialDate`: The day chosen when it first shows, without a `controller`; later changes are not read.
- `int months = 1`: How many months show side by side.
- `ValueChanged<DateTime>? onChanged`: Called with the day just chosen; the `controller` holds the whole choice.
- `int? firstWeekday`: The week's first day, a `DateTime` weekday; the locale's when null.

## Choose a day on the calendar

Choose a day in November, then browse to December and choose another. The date below the calendar follows the selection.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicCalendar(controller: schedule),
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
