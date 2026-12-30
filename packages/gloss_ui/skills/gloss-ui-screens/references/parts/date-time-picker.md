# Date-time picker: `GlossDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`GlossDatePicker`](date-picker.md) when the time doesn’t matter.
- [`GlossTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`GlossDateTimePicker(…)`

- `required DateTime? value`: The day and time; null while none is chosen.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day and time once both are complete; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `Widget? label`: The label as a widget, in place of `labelText`.
- `String? labelText`: The label above it.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `String? helperText`: The help text under it.
- `Widget? error`: The error as a widget, in place of `errorText`.
- `String? errorText`: The error text under it.
- `DateTime? currentDate`: Today, marked in the calendar.
- `RawTimeOfDay? initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    child: GlossDateTimePicker(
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
