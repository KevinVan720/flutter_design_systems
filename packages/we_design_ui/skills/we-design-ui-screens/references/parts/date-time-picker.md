# Date-time picker: `WeDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`WeDatePicker`](date-picker.md) when the time doesn’t matter.
- [`WeTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`WeDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while there is none.
- `required ValueChanged<DateTime?>? onChanged`: Called with both when they are taken; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: Its name, before the value.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today; the device's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `bool clearable = false`: Whether the calendar has a button to clear the date and time.
- `FocusNode? focusNode`: Its focus; its own when null.
- `WeStyle? calendarStyle`: The calendar's look over `WeThemeData.calendarStyle`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    child: WeDateTimePicker(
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
