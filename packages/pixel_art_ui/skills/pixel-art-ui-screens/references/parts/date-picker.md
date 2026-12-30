# Date picker: `PixelDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`PixelDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`PixelDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`PixelCalendar`](calendar.md) for a month that stays in view.

## How it is made

`PixelDatePicker(…)`

- `required DateTime? value`: The day chosen; null shows hintText.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day chosen, or null when it is cleared; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last.
- `String? labelText`: What it asks for, over it.
- `String? hintText`: Shown while nothing is chosen.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether a day is required: a star after the label, and said.
- `DateTime? currentDate`: Today; the clock's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day may be chosen; null: every day between the bounds.
- `bool clearable = false`: Whether a Clear key stands under the calendar while a day is chosen.
- `FocusNode? focusNode`: The focus node; null creates one.
- `PixelStyle? calendarStyle`: Overrides for the calendar it opens, as `PixelCalendar.style` reads them; its window takes `PixelThemeData.popoverStyle`.

Used with it: [`PixelGapY`](page.md).

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawWidgetsLocalizations;
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next ?? due),
            currentDate: DateTime(2026, 11, 12),
          ),
          const PixelGapY(6),
          Text(
            'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
          ),
        ],
      ),
    ),
  );
}
```
