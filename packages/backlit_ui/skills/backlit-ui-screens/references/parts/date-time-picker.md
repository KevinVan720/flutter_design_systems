# Date-time picker: `BacklitDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`BacklitDatePicker`](date-picker.md) when the time doesn’t matter.
- [`BacklitTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`BacklitDateTimePicker(…)`

- `required DateTime? value`: The chosen moment.
- `required ValueChanged<DateTime>? onChanged`: Called with the moment chosen; null disables it.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: The words over it.
- `String? hintText`: Shown while no moment is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: Today; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `bool? alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `FocusNode? focusNode`: Its focus.
- `BacklitStyle? calendarStyle`: The calendar's look over `BacklitThemeData.calendarStyle`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
    child: BacklitDateTimePicker(
      labelText: 'Call starts',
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
