# Date picker: `HyperDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`HyperDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`HyperDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`HyperCalendar`](calendar.md) for a month that stays in view.

## How it is made

`HyperDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime?>? onChanged`: Called with the chosen day, or null when it is cleared. Null disables the field.
- `required DateTime firstDate`: The earliest day that can be chosen.
- `required DateTime lastDate`: The latest day that can be chosen.
- `String? labelText`: The label above the field.
- `String? hintText`: The hint shown until a day is chosen.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field, which gets a red outline.
- `bool required = false`: Whether it has to be filled in.
- `DateTime? currentDate`: The day marked as today. Null uses the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Decides which days can be chosen.
- `bool clearable = false`: Whether the calendar has a button to clear the day.
- `FocusNode? focusNode`: The focus node of the field.
- `HyperStyle? calendarStyle`: The calendar's look over `HyperThemeData.calendarStyle`.

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperDatePicker(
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
