# Date picker: `KeycapDateField`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`KeycapDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`KeycapDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`KeycapCalendar`](calendar.md) for a month that stays in view.

## How it is made

`KeycapDateField(…)`

- `required DateTime? value`: The day chosen.
- `required ValueChanged<DateTime>? onChanged`: Called with the day chosen; null turns it off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last.
- `String? labelText`: The label above the well.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: What the well says before a day is chosen; null says "Choose a day" in English and ui_core's `datePickerHelpText` in another language.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it.
- `String? semanticLabel`: Its name, for a screen reader, when there is no `labelText`.
- `bool Function(DateTime)? selectable`: Which days can be chosen; every day when null.
- `DateTime? currentDate`: Today; the clock's when null.

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:keycap_ui/keycap_ui.dart';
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
          KeycapDateField(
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
