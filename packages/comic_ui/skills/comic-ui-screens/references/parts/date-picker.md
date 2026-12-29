# Date picker: `ComicDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ComicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ComicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ComicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ComicDatePicker(…)`

- `DateTime? value`: Selected due date.
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `String? errorText`: What is wrong, under the month, as a text field shows it: its month takes the danger ink and says it is invalid.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? currentDate`: Overrides the device's current date.
- `int? firstWeekday`: First column, with Monday as 1 and Sunday as 7; null: the language's.
- `List<String>? monthNames`: Optional month names, January first.
- `List<String>? dayNames`: Optional weekday names, Monday first.
- `String? previousLabel`: Overrides the localized previous-month label.
- `String? nextLabel`: Overrides the localized next-month label.
- `bool autofocus = false`: Whether the keys start on the chosen day (else today, or the nearest day allowed) when the calendar first shows, as they do in `showComicDatePicker`'s.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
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
