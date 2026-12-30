# Date picker: `StudioDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`StudioDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`StudioDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`StudioCalendar`](calendar.md) for a month that stays in view.

## How it is made

`StudioDatePicker(…)`

- `required DateTime? value`: Selected due date.
- `required ValueChanged<DateTime?>? onChanged`: Receives the chosen day.
- `required DateTime firstDate`: Earliest available date.
- `required DateTime lastDate`: Latest available date.
- `String? labelText`: The label above it.
- `String? hintText`: What it says while empty; when null, the localized `StudioLocalizations.datePickerHintText` ("Choose a day").
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `Widget? label`: The label as a widget, in `labelText`'s place (the widget wins): a `Text` is printed as the label is, any other widget as given.
- `Widget? hint`: The hint as a widget, in `hintText`'s place (the widget wins).
- `Widget? helper`: The note under it as a widget, in `helperText`'s place (the widget wins).
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the field invalid.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `bool clearable = true`: Whether a Clear key under the calendar empties a field that holds a day; false for a day the form must have.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class SetDueDate extends StatefulWidget {
  const SetDueDate({super.key});
  @override
  State<SetDueDate> createState() => _SetDueDateState();
}

class _SetDueDateState extends State<SetDueDate> {
  DateTime? due = DateTime(2026, 11, 12);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            currentDate: DateTime(2026, 11, 12),
          ),
          const SizedBox(height: 12),
          Text(switch (due) {
            final due? =>
              'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
            null => 'No due date',
          }),
        ],
      ),
    ),
  );
}
```
