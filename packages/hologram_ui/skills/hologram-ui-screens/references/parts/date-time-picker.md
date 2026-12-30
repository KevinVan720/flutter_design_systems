# Date-time picker: `HologramDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`HologramDatePicker`](date-picker.md) when the time doesn’t matter.
- [`HologramTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`HologramDateTimePicker(…)`

- `required DateTime? value`: The chosen day and time; null shows `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Called with the new day and time; null disables the field.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day to mark as today; null uses the date of the device.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all days from `firstDate` to `lastDate`.
- `bool? alwaysUse24HourFormat`: Whether the time has 24 hours; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `RawStyle? calendarStyle`: The style of the calendar, as `HologramCalendar.style`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    child: HologramDateTimePicker(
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
