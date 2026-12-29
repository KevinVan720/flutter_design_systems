# Date picker: `ClayDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ClayDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ClayDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ClayCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ClayDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime>? onChanged`: A day chosen; null disables it.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: The label above the field.
- `Widget? label`: The label above the field, as a widget: a `Text` takes Clay lettering.
- `String? hintText`: What the empty well says.
- `Widget? hint`: The hint in the empty field, as a widget.
- `String? helperText`: Help under the well.
- `Widget? helper`: Help under the field, as a widget.
- `String? errorText`: What is wrong, under the well.
- `Widget? error`: What is wrong, as a widget, in the danger text colour; it replaces the help.
- `DateTime? currentDate`: Today; null: the clock's.

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:clay_ui/clay_ui.dart';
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
          ClayDatePicker(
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
