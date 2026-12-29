# Date-time picker: `RetroDesktopDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`RetroDesktopDatePicker`](date-picker.md) when the time doesn’t matter.
- [`RetroDesktopTimeField`](time-picker.md) for a time that is the same every day.

## How it is made

`RetroDesktopDateTimePicker(…)`

- `required DateTime? value`: The day and time, or null while none is set.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new day and time: once a typed figure changes it, or once OK closes the calendar.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time a day picked without one takes: 9:00.
- `String? labelText`: The field's name: Call starts.
- `String? helperText`: Supporting text under the box; an error takes its place.
- `String? errorText`: What is wrong, under the box after the warning sign, the box's edge heavier.
- `String? semanticLabel`: Its spoken name when there is no `labelText`.
- `DateTime? currentDate`: The day the dialog's month marks as today.
- `bool Function(DateTime)? selectable`: Which days can be chosen, beside the bounds; null for all.
- `bool? alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `bool autofocus = false`: Whether it takes the focus as it first shows, on its first figure.

Used with it: [`RetroDesktopSurface`](page.md).

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: RetroDesktopDateTimePicker(
        labelText: 'Call starts',
        value: starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        onChanged: (next) => setState(() => starts = next),
      ),
    ),
  );
}
```
