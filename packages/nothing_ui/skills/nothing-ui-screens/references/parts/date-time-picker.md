# Date-time picker: `NothingDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`NothingDatePicker`](date-picker.md) when the time doesn’t matter.
- [`NothingTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`NothingDateTimePicker(…)`

- `required DateTime? value`: The chosen day and time; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time, or with null when they are cleared; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today; null takes that of the device.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; null allows all.
- `bool? alwaysUse24HourFormat`: Whether it has 24 hours; null follows the device.
- `bool clearable = false`: Whether the calendar has a button that clears the day and the time.
- `FocusNode? focusNode`: The focus node; null creates one.
- `NothingStyle? calendarStyle`: The style of the calendar, over `NothingThemeData.calendarStyle`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
    child: NothingDateTimePicker(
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
