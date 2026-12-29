# Date picker: `NeumorphicDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`NeumorphicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`NeumorphicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`NeumorphicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`NeumorphicDatePicker(…)`

- `DateTime? value`: Selected due date.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? currentDate`: The date used for the today marker, or the current date when null.
- `bool autofocus = false`: Whether the chosen day (else today, within the bounds) takes the focus as the picker mounts, as `RawCalendarDatePicker(autofocus:)` does.
- `String? errorText`: What is wrong, said under the calendar as a field says it: the look's error mark leads the words, and a screen reader hears the calendar as invalid, the words as its hint.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          NeumorphicDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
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
