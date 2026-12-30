# Date-time picker: `CarbonDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`CarbonDatePicker`](date-picker.md) when the time doesn’t matter.
- [`CarbonTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`CarbonDateTimePicker(…)`

- `required DateTime? value`: The date and time; null while a part of it is empty.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new date and time, or with null while it isn't complete; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `Widget? label`: The label above it, in place of `labelText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: The help text under it, in place of `helperText`.
- `String? errorText`: The error text under it.
- `Widget? error`: The error text under it, in place of `errorText`.
- `DateTime? currentDate`: The day marked as today; null uses the device's date.
- `CarbonTime? initialTime = const CarbonTime(hour: 9, minute: 0)`: The time the calendar offers while `value` is null; null leaves it empty.
- `bool? alwaysUse24HourFormat`: Whether it shows 24 hours instead of AM and PM; null follows the platform.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: CarbonDateTimePicker(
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
