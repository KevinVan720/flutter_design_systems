# Date picker: `MinimalDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`MinimalDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`MinimalDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`MinimalCalendar`](calendar.md) for a month that stays in view.

## How it is made

`MinimalDatePicker(…)`

- `required String labelText`: What it picks.
- `DateTime? value`: Selected due date.
- `String? hintText`: What an unset `value`'s pill says; null takes the localized "Choose".
- `ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `MinimalDatePickerMode mode = MinimalDatePickerMode.dateAndTime`: What it picks: a date, a time or both.
- `MinimalDatePickerPresentation presentation = MinimalDatePickerPresentation.compact`: Compact pills that open pickers, a boxed field beside text fields, the calendar inline, or scrolling wheels.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `bool use24HourFormat = true`: Whether it prints the 24-hour clock.
- `bool confirmSelection = false`: Raise the picker in a sheet that commits only on Done at every width (under `MinimalLayout.compact` it always does).
- `DateTime? currentDate`: The day the calendar outlines as today; none when null.
- `Widget? icon`: A glyph before the compact row's label.
- `FocusNode? focusNode`: The compact picker's first pill's focus (the date's, or the time's when it picks a time alone), for a caller that moves focus to it: a `RawFormField` round it, which a failed submit focuses; null keeps one of its own.
- `bool autofocus = false`: Whether an inline calendar takes the focus as it mounts, on its chosen day, so the arrow keys walk on from it.
- `String? errorText`: What is wrong, under the picker in the destructive colour, as a `MinimalFormField` prints it; the value's edge and focus ring turn destructive and each value is heard as invalid.
- `bool invalid = false`: Whether the value is wrong with no message of its own (shadcn/ui's `aria-invalid`): the edge and the focus ring in the destructive colour, heard as invalid.

## Its pieces

`MinimalDatePickerMode`: `date`, `time`, `dateAndTime`

`MinimalDatePickerPresentation`: `compact`, `field`, `inline`, `wheel`

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            labelText: 'Due date',
            mode: MinimalDatePickerMode.date,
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
