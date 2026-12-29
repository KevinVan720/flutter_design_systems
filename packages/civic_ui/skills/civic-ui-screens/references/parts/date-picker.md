# Date picker: `CivicDateInput`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`CivicDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`CivicDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`CivicCalendar`](calendar.md) for a month that stays in view.

## How it is made

`CivicDateInput(…)`

- `required String dayLabel`: Label on the day entry.
- `required String monthLabel`: Label on the month entry.
- `required String yearLabel`: Label on the year entry.
- `String? labelText`: Names the whole date.
- `String? helperText`: An example of the answer.
- `String? errorText`: What is wrong with the date; null while it is fine.
- `Widget? label`: The label as a widget, in place of `labelText`: a `Text` is set as the label's words are, and a screen reader hears its text.
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `Widget? error`: The error as a widget, in place of `errorText`: it puts the field in error.
- `Set<CivicDatePart> errorParts = const {}`: The boxes to put right.
- `bool isPageHeading = false`: Whether the question is the page's heading.
- `TextEditingController? dayController`: The day's words; the box's own when null.
- `TextEditingController? monthController`: The month's words.
- `TextEditingController? yearController`: The year's words.
- `FocusNode? dayFocusNode`: The day box's focus; an error summary's link focuses it.
- `FocusNode? monthFocusNode`: The month box's focus.
- `FocusNode? yearFocusNode`: The year box's focus.
- `void Function(CivicDatePart, String)? onChanged`: Called with the box and its text as they are typed.
- `bool enabled = true`: Whether the boxes take input.

## Its pieces

`CivicDatePart`: `day`, `month`, `year`

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetDueDate extends StatelessWidget {
  const SetDueDate({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: const CivicDateInput(
        labelText: 'Due date',
        helperText: 'For example, 12 11 2026',
        dayLabel: 'Day',
        monthLabel: 'Month',
        yearLabel: 'Year',
      ),
    ),
  );
}
```
