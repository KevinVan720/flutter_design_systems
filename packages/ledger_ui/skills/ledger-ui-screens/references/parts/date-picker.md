# Date picker: `LedgerDateField`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`LedgerDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`LedgerDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`LedgerDatePicker`](calendar.md) for a month that stays in view.

## How it is made

`LedgerDateField(…)`

- `required DateTime? value`: Selected due date.
- `required ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `String? labelText`: What the day is of, over the line in the small capitals; its spoken name and its sheet's title.
- `String? hintText`: Shown while no day is chosen; ui_core's `datePickerHelpText` ("Select date" in English) when null.
- `String? helperText`: Help under the rule.
- `String? errorText`: What is wrong, under the rule in the danger red.
- `bool isRequired = false`: Whether a day must be chosen.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? currentDate`: The day the calendar rings; none when null.
- `VoidCallback? onClear`: Called when the reader clears the day (an optional one): its sheet then offers Clear beside Done once a day is chosen.
- `FocusNode? focusNode`: Its focus; the field's own when null.
- `bool autofocus = false`

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:ledger_ui/ledger_ui.dart';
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
          LedgerDateField(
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
