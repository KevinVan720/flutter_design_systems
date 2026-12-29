# Date-time picker: `SpectrumDatePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`SpectrumTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`SpectrumDatePicker(…)`

- `required DateTime? value`: The chosen date and time.
- `required ValueChanged<DateTime?>? onChanged`: Called with the chosen date and time. Null disables the field.
- `required DateTime firstDate`: The earliest day that can be chosen.
- `required DateTime lastDate`: The latest day that can be chosen.
- `bool showsTime = false`: Set to true to choose a time with the day.
- `bool? alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.
- `DateTime? currentDate`: The day marked as today. Null uses the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Decides which days can be chosen.
- `int months = 1`: How many months stand side by side.
- `String? labelText`: The label above the field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `SpectrumStyle? calendarStyle`: The calendar's look over `SpectrumThemeData.calendarStyle`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
    child: SpectrumDatePicker(
      showsTime: true,
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next ?? starts),
    ),
  );
}
```
