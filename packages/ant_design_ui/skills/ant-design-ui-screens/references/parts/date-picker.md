# Date picker: `AntDatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`AntDateRangePicker`](date-range-picker.md) for a first and a last day.
- [`AntCalendar`](calendar.md) for a month that stays in view.

## How it is made

`AntDatePicker(…)`

- `required DateTime? value`: The day; null while the field is not filled.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day, or null when a part of it is taken away; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `bool showTime = false`: Whether a time belongs to the day; it is chosen beside the calendar.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `DateTime? currentDate`: The day marked as today; the device's when null.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it on a phone while it is empty; the localized "Select date" when null.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `AntStyle? popupStyle`: The look of the panel under it over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDatePicker(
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
