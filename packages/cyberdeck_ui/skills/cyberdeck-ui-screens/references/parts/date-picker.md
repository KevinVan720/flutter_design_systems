# Date picker: `CyberdeckDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`CyberdeckDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`CyberdeckDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`CyberdeckCalendar`](calendar.md) for a month that stays in view.

## How it is made

`CyberdeckDatePicker(…)`

- `required DateTime? value`: Currently chosen date, or null.
- `required ValueChanged<DateTime?>? onChanged`: Called when a date is chosen; null disables the picker.
- `required DateTime firstDate`: Earliest selectable date.
- `required DateTime lastDate`: Latest selectable date.
- `String? labelText`: Optional label above the field.
- `String? hintText`: Placeholder text when `value` is null.
- `String? errorText`: Optional validation error message.
- `Widget? label`: The label above the field, any widget, in place of `labelText`.
- `Widget? hint`: What shows while `value` is null, any widget, in place of `hintText`.
- `Widget? error`: What is wrong, any widget, in place of `errorText`.
- `CyberdeckStyle? calendarStyle`: Overrides for the month it opens, as `CyberdeckCalendar.style`.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
          CyberdeckDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) {
              if (next != null) setState(() => due = next);
            },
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
