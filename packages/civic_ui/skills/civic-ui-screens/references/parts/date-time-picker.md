# Date-time picker: `CivicDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`CivicDateInput`](date-picker.md) when the time doesn’t matter.
- [`CivicTimeInput`](time-picker.md) for a time that is the same every day.

## How it is made

`CivicDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null for none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day and the time when both are complete, and with null when one of them is deleted.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label.
- `String? helperText`: The help text under the label, such as an example.
- `String? errorText`: The error text; null when there is no error.
- `String? chooseLabel`: The label of the button for the calendar; "Choose date and time" in the app's language when null.
- `DateTime? currentDate`: The day marked as today; the device's date when null.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time in the opened calendar while `value` is null, 9:00 unless you set it.
- `bool? alwaysUse24HourFormat`: Whether it uses 24 hours; as the device or the language does when null.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:civic_ui/civic_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: CivicDateTimePicker(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      errorText: _starts == null ? 'Choose when the call starts.' : null,
      value: _starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (when) => setState(() => _starts = when),
    ),
  );
}
```
