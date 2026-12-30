# Date-time picker: `TermDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`TermDatePicker`](date-picker.md) when the time doesn’t matter.
- [`TermTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`TermDateTimePicker(…)`

- `required DateTime? value`: The day and time, or null while none is set.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time: once a typed figure changes it, or once OK closes the calendar.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time a day picked without one takes: 9:00.
- `String? labelText`: The field's name: Call starts.
- `String? helperText`: Help in the frame's bottom line.
- `String? errorText`: What is wrong, after the `✗`.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `bool alwaysUse24HourFormat = true`: Whether the clock runs to 24 (a terminal's way); false follows the platform.
- `bool autofocus = false`

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: TermDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
