# Date-time picker: `MinimalDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`MinimalDatePicker`](date-picker.md) when the time doesn’t matter.
- [`MinimalTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`MinimalDateTimePicker(…)`

- `required String labelText`: The field's name: Call starts.
- `required DateTime? value`: The day and time, or null while none is set.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time: once a typed figure changes it, or once OK closes the calendar.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time a day picked without one takes: 9:00.
- `String? helperText`: The help text under it.
- `String? errorText`: What is wrong, under the box in the destructive colour; its rim turns destructive too.
- `DateTime? currentDate`: The day the calendar marks as today; none when null.
- `bool Function(DateTime)? selectable`: Which days can be chosen, beside the bounds; null for all.
- `bool use24HourFormat = true`: Whether it prints the 24-hour clock.
- `bool autofocus = false`: Whether it takes the focus as it first shows, on its first figure.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    child: MinimalDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
