# Date-time picker: `AuroraDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`AuroraDatePicker`](date-picker.md) when the time doesn’t matter.
- [`AuroraTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`AuroraDateTimePicker(…)`

- `required DateTime? value`: The chosen date and time.
- `required ValueChanged<DateTime?>? onChanged`: Called with the chosen date and time, or null when they are cleared. Null disables the field.
- `required DateTime firstDate`: The earliest day that can be chosen.
- `required DateTime lastDate`: The latest day that can be chosen.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown until a date and time are chosen.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today. Null uses the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Decides which days can be chosen.
- `bool? alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.
- `bool clearable = false`: Whether the calendar has a button to clear the date and time.
- `FocusNode? focusNode`: The focus node of the field.
- `AuroraStyle? calendarStyle`: The style of the calendar, over `AuroraThemeData.calendarStyle`.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    child: AuroraDateTimePicker(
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
