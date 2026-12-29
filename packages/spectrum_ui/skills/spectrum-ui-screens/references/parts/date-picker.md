# Date picker: `SpectrumDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`SpectrumDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`SpectrumCalendar`](calendar.md) for a month that stays in view.

## How it is made

`SpectrumDatePicker(…)`

- `required DateTime? value`: The chosen day.
- `required ValueChanged<DateTime?>? onChanged`: Called with the chosen day, or null when it is cleared. Null disables the field.
- `required DateTime firstDate`: The earliest day that can be chosen.
- `required DateTime lastDate`: The latest day that can be chosen.
- `bool showTime = false`: Whether a time belongs to the day; it stands under the calendar.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `DateTime? currentDate`: The day marked as today. Null uses the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Decides which days can be chosen.
- `int months = 1`: How many months the calendar shows beside each other.
- `String? labelText`: The label above the field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `SpectrumSize? size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.
- `SpectrumStyle? calendarStyle`: The calendar's look over `SpectrumThemeData.calendarStyle`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          SpectrumDatePicker(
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
