# Date picker: `ApplianceDateField`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`ApplianceDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`ApplianceDateTimePicker`](date-time-picker.md) for a day and a time together.
- [`ApplianceCalendar`](calendar.md) for a month that stays in view.

## How it is made

`ApplianceDateField(…)`

- `required DateTime? value`: Selected due date.
- `required ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `required DateTime firstDate`: Earliest available date.
- `required DateTime lastDate`: Latest available date.
- `String? labelText`: The label over the well.
- `String? hintText`: What the well says before a day is chosen; null reads the reader's words for it ("Select date").
- `String? helperText`: Help under the well.
- `String? errorText`: What is wrong, under the well.
- `Widget? label`: The label as a widget, drawn over `labelText`: a `Text` keeps the label's lettering, any other widget is drawn as given.
- `Widget? hint`: The hint as a widget, drawn over `hintText` while the field is empty: a `Text` in the hint's print, any other widget as given.
- `Widget? helper`: The help as a widget, drawn over `helperText`: a `Text` in the help's print, any other widget as given.
- `Widget? error`: The error as a widget, drawn over `errorText` beside the fault lamp; given, the field is in error.
- `String? semanticLabel`: The field's name for a screen reader, when `labelText` is not shown.
- `bool Function(DateTime)? selectable`: Whether a day can be chosen; null: every day between the two.
- `DateTime? currentDate`: Today, for the calendar's mark; the clock's otherwise.
- `FocusNode? focusNode`: The field's focus, for a caller that moves focus to it: a `RawFormField` round it, which a failed submit focuses; null keeps one of its own.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:appliance_ui/appliance_ui.dart';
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
          ApplianceDateField(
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
