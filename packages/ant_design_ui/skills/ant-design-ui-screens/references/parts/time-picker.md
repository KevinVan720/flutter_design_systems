# Time picker: `AntTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`AntDatePicker`](date-time-picker.md) for a time on a certain day.
- [`AntInputNumber`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`AntTimePicker(…)`

- `required AntTimeOfDay? value`: The time; null while the field is not filled.
- `required ValueChanged<AntTimeOfDay?>? onChanged`: Called with the time once it is whole, or null when a part is taken away; null turns the field off.
- `bool showSeconds = false`: Whether it has seconds.
- `int minuteStep = 1`: How many minutes one row of the list is from the next.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `String? labelText`: Its name, over it.
- `String? hintText`: What stands in it on a phone while it is empty; the localized "Select time" when null.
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

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  AntTimeOfDay? reminder = const AntTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntTimePicker(
          labelText: 'Reminder',
          value: reminder,
          onChanged: (next) => setState(() => reminder = next),
        ),
        const SizedBox(height: 12),
        Text(
          reminder == null
              ? 'Set a time'
              : "Reminder: ${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}",
        ),
      ],
    ),
  );
}
```
