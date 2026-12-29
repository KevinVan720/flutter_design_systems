# Date-time picker: `HologramDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`HologramDatePicker`](date-picker.md) when the time doesn’t matter.
- [`HologramTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`HologramDateTimePicker(…)`

- `required DateTime? value`: The chosen moment; null shows `hintText`.
- `required ValueChanged<DateTime>? onChanged`: Called with the moment committed; null turns the field off.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Words shown while nothing is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it, in place of `helperText`.
- `bool required = false`: Whether a moment is required: a star after the label, and said.
- `DateTime? currentDate`: Today; null: the clock's.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `bool? alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `FocusNode? focusNode`: Its focus; null: its own.
- `RawStyle? calendarStyle`: Overrides for the calendar, as `HologramCalendar.style` reads them.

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
