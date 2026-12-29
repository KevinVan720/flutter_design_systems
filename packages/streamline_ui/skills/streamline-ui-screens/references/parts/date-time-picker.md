# Date-time picker: `StreamlineDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`StreamlineDatePicker`](date-picker.md) when the time doesn’t matter.
- [`StreamlineTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`StreamlineDateTimePicker(…)`

- `required DateTime? value`: The chosen moment.
- `required ValueChanged<DateTime>? onChanged`: Called with the moment chosen; null turns it off.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? label`: The words above the window.
- `String? hintText`: Shown while no moment is chosen.
- `String? helperText`: Help below the window.
- `String? errorText`: An error below the window, in place of `helperText`.
- `DateTime? currentDate`: Today; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `int minuteStep = 1`: The minutes between two rows of the minutes' drum; it divides 60.
- `bool? alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `FocusNode? focusNode`: The focus node.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: StreamlineDateTimePicker(
      label: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
