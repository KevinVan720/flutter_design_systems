# Date-time picker: `ClayDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`ClayDatePicker`](date-picker.md) when the time doesn’t matter.
- [`ClayTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`ClayDateTimePicker(…)`

- `required DateTime? value`: The date and time; null while something in it is missing.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date and time, or with null when something in it is cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `Widget? label`: A widget in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: A widget in place of `errorText`.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `ClayTime? initialTime = const ClayTime(hour: 9, minute: 0)`: The time that the calendar begins with while `value` is null; null leaves it to be typed.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:clay_ui/clay_ui.dart';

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
    child: ClayDateTimePicker(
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
