# Date-time picker: `SpectrumDatePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`SpectrumTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`SpectrumDatePicker(…)`

- `required DateTime? value`: The date; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the date when it is complete, and with null when a part of it is deleted; null disables it.
- `required DateTime firstDate`: The first date that can be chosen.
- `required DateTime lastDate`: The last date that can be chosen.
- `bool showTime = false`: Whether it asks for a time too.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device does when null.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `int months = 1`: How many months are side by side in the calendar.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `SpectrumStyle? calendarStyle`: The style of the calendar, over `SpectrumThemeData.calendarStyle`.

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
      showTime: true,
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
