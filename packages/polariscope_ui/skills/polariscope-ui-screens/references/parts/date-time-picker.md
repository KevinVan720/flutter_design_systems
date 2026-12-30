# Date-time picker: `PolariscopeDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`PolariscopeDatePicker`](date-picker.md) when the time doesn’t matter.
- [`PolariscopeTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`PolariscopeDateTimePicker(…)`

- `required DateTime? value`: The chosen day and time.
- `required ValueChanged<DateTime>? onChanged`: Called with the chosen day and time; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? label`: The label above it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `bool? alwaysUse24HourFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
    child: PolariscopeDateTimePicker(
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
