# Date picker: `RetroDesktopDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`RetroDesktopDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`RetroDesktopDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`RetroDesktopCalendar`](calendar.md) for a month that stays in view.

## How it is made

`RetroDesktopDatePicker(…)`

- `DateTime? value`: Selected due date.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? today`: The day outlined as today, and shown when there is no `value`; null: the device's date.
- `bool autofocus = false`: Whether the chosen day (or the month's first day it may take) takes the focus when the picker first appears, as in a dialog that opens on it.
- `String? errorText`: What is wrong, said under the calendar as a field says it, the warning sign leading the words; the calendar's box takes the heavier edge, and a screen reader hears it as invalid, the words as its hint.

Used with it: [`RetroDesktopSurface`](page.md).

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopDatePicker(
              firstDate: DateTime(2026, 11),
              lastDate: DateTime(2026, 12, 31),
              value: due,
              onChanged: (next) => setState(() => due = next),
            ),
            const SizedBox(height: 12),
            Text(
              'Due: ${RawWidgetsLocalizations.of(context).formatMediumDate(due)}',
            ),
          ],
        ),
      ),
    ),
  );
}
```
