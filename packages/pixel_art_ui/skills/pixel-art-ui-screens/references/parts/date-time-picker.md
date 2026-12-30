# Date-time picker: `PixelDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`PixelDatePicker`](date-picker.md) when the time doesn’t matter.
- [`PixelTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`PixelDateTimePicker(…)`

- `required DateTime? value`: The day and time, or null while none is set.
- `required ValueChanged<DateTime>? onChanged`: Called with the day and time once OK, or Enter in the time, closes the window.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The field's name: Call starts.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: Help under it: Calls last 30 minutes.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `DateTime? currentDate`: Today, marked in the calendar.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen, such as only weekdays; null allows them all.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; as the platform says when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PixelStyle? calendarStyle`: The style of the calendar, as in `PixelCalendar.style`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: PixelDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
