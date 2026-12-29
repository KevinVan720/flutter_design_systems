# Date-time picker: `GlassDatePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

## How it is made

`GlassDatePicker(…)`

- `required DateTime value`: The chosen day and time.
- `required ValueChanged<DateTime>? onChanged`: Called with the day or time chosen, the other part of `value` kept; null: it can't be used.
- `required DateTime firstDate`: The earliest day the calendar offers.
- `required DateTime lastDate`: The latest day the calendar offers.
- `GlassDateWheelMode mode = GlassDateWheelMode.date`: A day (`GlassDateWheelMode.date`), a time, or a day and a time.
- `DateTime? currentDate`: Today, its number in the accent colour on a faint disc of it in the calendar; null: the device's today.
- `bool Function(DateTime)? selectable`: Which days the calendar lets be chosen, beside the bounds; null for all.
- `bool? use24HourFormat`: A 24-hour clock; null: the platform's choice.
- `GlassTextFieldStyle? fieldStyle`: With a Mac's sizes, what the typed day and time lie in: a white box with a line (`GlassTextFieldStyle.bordered`) when null, or a grey capsule (`GlassTextFieldStyle.filled`).
- `String? semanticLabel`: What a screen reader calls it, as the label beside it reads.
- `Brightness? brightness`: Light or dark; the platform's when null.

## Its pieces

`GlassDateWheelMode`: `date`, `time`, `dateAndTime`

`GlassTextFieldStyle`: `filled`, `bordered`, `glass`, `plain`

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      const Text('Call starts'),
      GlassDatePicker(
        semanticLabel: 'Call starts',
        mode: GlassDateWheelMode.dateAndTime,
        value: starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (next) => setState(() => starts = next),
      ),
    ],
  );
}
```
