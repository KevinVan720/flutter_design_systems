# Date picker: `HologramDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`HologramDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`HologramDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`HologramCalendar`](calendar.md) for a month that stays in view.

## How it is made

`HologramDatePicker(…)`

- `required DateTime? value`: The chosen day; null shows `hintText`.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen, or null when it is cleared; null turns the field off.
- `required DateTime firstDate`: The first day it offers.
- `required DateTime lastDate`: The last day it offers.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Words shown while no day is chosen.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it, in place of `helperText`.
- `bool required = false`: Whether a day is required: a star after the label, and said.
- `DateTime? currentDate`: Today; null: the clock's.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `bool clearable = false`: Whether a Clear key stands under the calendar while a day is chosen.
- `FocusNode? focusNode`: Its focus; null: its own.
- `RawStyle? calendarStyle`: Overrides for the calendar it opens, as `HologramCalendar.style` reads them.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:hologram_ui/hologram_ui.dart';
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
          HologramDatePicker(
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
