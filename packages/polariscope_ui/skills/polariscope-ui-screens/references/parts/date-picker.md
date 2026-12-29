# Date picker: `PolariscopeDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`PolariscopeDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`PolariscopeDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`PolariscopeCalendar`](calendar.md) for a month that stays in view.

## How it is made

`PolariscopeDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen, or null when cleared; null disables it.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? label`: The words over it.
- `String? hintText`: Shown while no day is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `DateTime? currentDate`: Today; the clock's day when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen.
- `bool clearable = false`: Whether the calendar offers a key to clear the day.
- `FocusNode? focusNode`: Its focus.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            label: 'Due date',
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
