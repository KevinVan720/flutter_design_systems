# Date-time picker: `AntDatePicker`

A date-time picker takes a day and a time as one answer.

**Use it** for one moment, such as the start of a call.

**Use instead:**

- [`AntTimePicker`](time-picker.md) for a time that is the same every day.

## How it is made

`AntDatePicker(…)`

- `required DateTime? value`: The day; null while the field is not filled.
- `required ValueChanged<DateTime?>? onChanged`: Called with the day, or null when a part of it is taken away; null turns the field off.
- `required DateTime firstDate`: The first day that can be chosen.
- `required DateTime lastDate`: The last day that can be chosen.
- `bool showTime = false`: Whether a time belongs to the day; it is chosen beside the calendar.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `DateTime? currentDate`: The day marked as today; null takes the device's date.
- `bool Function(DateTime)? selectableDayPredicate`: Whether a day can be chosen; all can when null.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it on a phone while it is empty; the localized "Select date" when null.
- `String? helperText`: A line of help under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `AntSize? size`: How large it is; its form's size when null, and the middle one outside one.
- `AntFieldVariant? variant`: How its box looks; as its form says when null.
- `String? semanticLabel`: What a screen reader calls it, where no `labelText` shows a name.
- `AntStyle? popupStyle`: The look of the panel under it over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSize`: `small`, `middle`, `large`

## Schedule a call

Type a day and a time into the field, or open the calendar: pick a day, set the time, then OK. Cancel or Escape leaves the call as it was.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ScheduleCall extends StatefulWidget {
  const ScheduleCall({super.key});

  @override
  State<ScheduleCall> createState() => _ScheduleCallState();
}

class _ScheduleCallState extends State<ScheduleCall> {
  var starts = DateTime(2026, 11, 12, 9);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: AntDatePicker(
      showTime: true,
      labelText: 'Call starts',
      helperText: 'Calls last 30 minutes.',
      value: starts,
      firstDate: DateTime(2026, 11),
      lastDate: DateTime(2026, 12, 31),
      currentDate: DateTime(2026, 11, 10),
      onChanged: (next) => setState(() => starts = next ?? starts),
    ),
  );
}
```
