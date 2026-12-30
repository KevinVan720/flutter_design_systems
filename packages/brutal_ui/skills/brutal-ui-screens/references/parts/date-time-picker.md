# Date-time picker: `BrutalDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`BrutalDatePicker`](date-picker.md) when the time doesn’t matter.
- [`BrutalTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`BrutalDateTimePicker(…)`

- `required DateTime? value`: The day and time; null while there is none.
- `required ValueChanged<DateTime?>? onChanged`: A day and a time committed or typed, or null when a figure is cleared; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `DateTime? currentDate`: Today, marked in the calendar.
- `BrutalTime? initialTime = const BrutalTime(hour: 9, minute: 0)`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.

## Its pieces

`BrutalTime(…)`

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    child: BrutalDateTimePicker(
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
