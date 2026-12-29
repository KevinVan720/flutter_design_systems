# Date picker: `Fluent2DatePicker`

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [`Fluent2DateRangePicker`](date-range-picker.md) for a first and a last day.
- [`Fluent2DateTimePicker`](date-time-picker.md) for a day and a time together.
- [`Fluent2Calendar`](calendar.md) for a month that stays in view.

## How it is made

`Fluent2DatePicker(…)`

- `required DateTime? value`: Selected due date.
- `required ValueChanged<DateTime>? onChanged`: Receives the chosen day.
- `String? semanticLabel`: What a screen reader calls the field; null reads the surrounding form field's label.
- `String? hintText`: The text before a date is chosen; null is "Select a date..." in the app's language.
- `Widget? hint`: `hintText` as a widget of the app's own, drawn in its place in the placeholder's type and text colour; `hintText` (or a `Text`'s words) still names the field to a screen reader.
- `DateTime? firstDate`: Earliest available date.
- `DateTime? lastDate`: Latest available date.
- `DateTime? today`: The day the calendar marks as today; null is the clock's.
- `String Function(DateTime)? format`: The text for a date; null is the locale's short date (Nov 4, 2026).
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`
- `Fluent2InputSize size = Fluent2InputSize.medium`: Fluent's `size`: how large it is drawn.
- `bool invalid = false`: Whether it shows Fluent's invalid state, its edge in the danger colour.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

`Fluent2InputSize`: `small`, `medium`, `large`

## Set a due date

Set a due date in November. Some looks open a calendar from a field, others display it in place, and Civic takes the date as three numbers.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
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
          Fluent2DatePicker(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 12, 31),
            semanticLabel: 'Due date',
            value: due,
            onChanged: (next) => setState(() => due = next),
            today: DateTime(2026, 11, 12),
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
