# Date-time picker: `ExpressiveDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`ExpressiveDatePicker`](date-picker.md) when the time doesn’t matter.
- [`ExpressiveTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`ExpressiveDateTimePicker(…)`

- `required DateTime? value`: The day and time, or null while none is set.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time: once a typed figure changes it, or once OK closes the calendar.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? label`: The field's name: Call starts.
- `String? supportingText`: The line under the field.
- `String? errorText`: What is wrong, under the field in the error colour: the outline and the label take the error colour.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time a day picked without one takes: 9:00.
- `DateTime? currentDate`: As `ExpressiveDatePicker.currentDate`.
- `bool Function(DateTime)? selectableDayPredicate`: As `ExpressiveDatePicker.selectableDayPredicate`.
- `int? firstDayOfWeek`: As `ExpressiveDatePicker.firstDayOfWeek`.
- `bool? alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `bool autofocus = false`: Whether it takes the focus as it first shows, on its first figure.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    child: ExpressiveDateTimePicker(
      label: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
