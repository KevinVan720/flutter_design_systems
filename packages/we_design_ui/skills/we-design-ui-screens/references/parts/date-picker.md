# Date picker: `WeDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`WeDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`WeDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`WeCalendar`](calendar.md) for a month that stays in view.

## How it is made

`WeDatePicker(…)`

- `required DateTime? value`: The day; null while there is none.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen, or null when it is cleared; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `String? labelText`: Its name, before the value.
- `String? hintText`: Words in the empty field.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today; the device's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `bool clearable = false`: Whether the calendar has a button that takes the day away.
- `FocusNode? focusNode`: Its focus; its own when null.
- `WeStyle? calendarStyle`: The calendar's look over `WeThemeData.calendarStyle`.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next ?? due),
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
