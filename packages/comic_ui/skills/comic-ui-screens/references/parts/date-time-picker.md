# Date-time picker: `ComicDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`ComicDatePicker`](date-picker.md) when the time doesn’t matter.
- [`ComicTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`ComicDateTimePicker(…)`

- `required DateTime? value`: The day and time; null while there is none.
- `required ValueChanged<DateTime?>? onChanged`: A day and a time committed or typed, or null when a figure is cleared; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: What it asks for, over it, and the dialog's title.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `bool required = false`: Whether the label carries the form's required mark.
- `DateTime? currentDate`: Today, marked in the calendar.
- `ComicTime? initialTime = const ComicTime(9, 0)`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.

## Its pieces

`ComicTime(hour, minute)`

- `int hour`: Hour, 0 through 23.
- `int minute`: Minute, 0 through 59.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:comic_ui/comic_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: ComicDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: _starts == null ? 'Choose when the call starts.' : null,
      value: _starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (when) => setState(() => _starts = when),
    ),
  );
}
```
