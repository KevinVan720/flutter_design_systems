# Date-time picker: `GlossDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`GlossDatePicker`](date-picker.md) when the time doesn’t matter.
- [`GlossTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`GlossDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while none is chosen.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day at the time once both are whole; null turns the field off.
- `required DateTime firstDate`: The earliest day it takes.
- `required DateTime lastDate`: The latest day it takes.
- `Widget? label`: The field's label as a widget; wins over `labelText`.
- `String? labelText`: The field's label as text.
- `Widget? helper`: The help under the field as a widget; wins over `helperText`.
- `String? helperText`: The help under the field as text.
- `Widget? error`: What is wrong as a widget; wins over `errorText`.
- `String? errorText`: What is wrong, under the field, as text.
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
