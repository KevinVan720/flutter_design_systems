# Date-time picker: `Fluent2DateTimePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`Fluent2DatePicker`](date-picker.md) when the time doesn’t matter.
- [`Fluent2TimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`Fluent2DateTimePicker(…)`

- `required DateTime? value`: The day and the time; null while none is chosen.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day at the time once both are whole; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `DateTime? today`: Today, marked in the calendar.
- `RawTimeOfDay? initialTime`: The time the popup offers while there is no value: 9:00. Null leaves it empty, so OK waits for one.
- `bool? alwaysUse24HourFormat`: Whether the time is written in 24 hours; null: as the platform says.
- `String? semanticLabel`: What a screen reader calls the field; null: its form field's label.
- `Fluent2InputAppearance appearance = Fluent2InputAppearance.outline`: The input's appearance, as `Fluent2TextField`'s.
- `bool invalid = false`: Whether the value is wrong, drawn as the input's error, outside a form field.

## Its pieces

`Fluent2InputAppearance`: `outline`, `underline`, `filledDarker`, `filledLighter`

Used with it: [`Fluent2FormField`](form-field.md).

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  DateTime? _starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Fluent2FormField(
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      validationMessage: _starts == null
          ? 'Choose when the call starts.'
          : null,
      child: Fluent2DateTimePicker(
        value: _starts,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 10),
        onChanged: (when) => setState(() => _starts = when),
      ),
    ),
  );
}
```
