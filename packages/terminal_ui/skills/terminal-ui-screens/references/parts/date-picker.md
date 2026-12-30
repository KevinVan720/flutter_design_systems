# Date picker: `TermDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`TermDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`TermDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`TermCalendar`](calendar.md) for a month that stays in view.

## How it is made

`TermDatePicker(…)`

- `required DateTime? value`: Selected due date.
- `required ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `required DateTime firstDate`: Earliest available date.
- `required DateTime lastDate`: Latest available date.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while nothing is chosen; null shows how a date is written, such as "yyyy-mm-dd".
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, in place of `helperText`.
- `Widget? label`: A widget in place of `labelText`.
- `Widget? helper`: A widget in place of `helperText`.
- `Widget? error`: A widget in place of `errorText`.
- `DateTime? currentDate`: The day that is marked as today; null takes the device's date.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  var due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
```
