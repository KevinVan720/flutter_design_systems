# Date picker: `SketchDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`SketchDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`SketchDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`SketchCalendar`](calendar.md) for a month that stays in view.

## How it is made

`SketchDatePicker(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen; null turns the field off.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: What it asks for, over it.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Text shown while no day is chosen.
- `Widget? hint`: Shown while nothing is chosen, in place of `hintText`.
- `String? helperText`: Help under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: A widget in place of `errorText`.
- `DateTime? currentDate`: Today; null: the clock's.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `bool clearable = false`: Whether the field can be cleared.
- `SketchStyle? calendarStyle`: The style of the calendar; it overrides `SketchThemeData.calendarStyle`.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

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
          SketchDatePicker(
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
