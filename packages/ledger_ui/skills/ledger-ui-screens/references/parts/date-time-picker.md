# Date-time picker: `LedgerDateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`LedgerDateField`](date-picker.md) when the time doesn’t matter.
- [`LedgerDatePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`LedgerDateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while it isn't complete.
- `required ValueChanged<DateTime?>? onChanged`: Called with the new value, or with null while it isn't complete; null disables it.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: The label above it.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `RawTimeOfDay? initialTime = const RawTimeOfDay(hour: 9, minute: 0)`: The time to begin with in the sheet; null leaves it empty.
- `DateTime? currentDate`: The day marked as today.
- `bool Function(DateTime)? selectable`: Whether a day can be chosen; null allows every day.
- `bool use24hFormat = false`: Whether to use the 24-hour clock.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    child: LedgerDateTimePicker(
      labelText: 'Call starts',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      onChanged: (next) => setState(() => starts = next),
    ),
  );
}
```
