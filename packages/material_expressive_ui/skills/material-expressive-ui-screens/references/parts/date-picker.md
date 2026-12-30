# Date picker: `ExpressiveDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ExpressiveDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ExpressiveDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ExpressiveCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ExpressiveDatePicker(…)`

- `DateTime? selected`: Selected due date.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `bool Function(DateTime)? selectableDayPredicate`: Refuses days beyond the bounds (a closed weekday, a booked night).
- `int? firstYear`: The calendar's first year; 1900 when null.
- `int? lastYear`: The calendar's last year; 2100 when null.
- `DateTime? initialMonth`: The month shown first; `selected`'s (or `currentDate`'s) when null.
- `ExpressiveDatePickerMode initialMode = ExpressiveDatePickerMode.picker`: The mode shown first.
- `ValueChanged<ExpressiveDatePickerMode>? onModeChanged`: Called when the user switches modes.
- `Widget? title`: The header's title; "Select date" ("Enter date" typing) when null.
- `Widget? headline`: The header's headline; the selected date (or "Selected date") when null.
- `bool showHeader = true`: Whether the header (title, headline, toggle, divider) shows.
- `bool showModeToggle = true`: Whether the header's mode toggle shows.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `int? firstDayOfWeek`: The weekday the calendar's weeks start on (`DateTime.monday` … `DateTime.sunday`); the locale's (`ExpressiveLocalizations.firstDayOfWeek`) when null.
- `String? errorText`: What is wrong, under the picker in the error colour, as an `ExpressiveFormField` writes it, and said with the picker as its hint.

## Its pieces

`ExpressiveDatePickerMode`: `picker`, `input`

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            selected: due,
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
