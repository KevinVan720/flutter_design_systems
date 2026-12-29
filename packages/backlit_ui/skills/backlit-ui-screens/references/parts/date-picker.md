# Date picker: `BacklitDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`BacklitDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`BacklitDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`BacklitCalendar`](calendar.md) for a month that stays in view.

## How it is made

`BacklitDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen, or null when cleared; null disables it.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: The words over it.
- `String? hintText`: Shown while no day is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: Today; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `bool clearable = false`: Whether the calendar offers a button to clear the day.
- `FocusNode? focusNode`: Its focus.
- `BacklitStyle? calendarStyle`: The calendar's look over `BacklitThemeData.calendarStyle`.

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitDatePicker(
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
