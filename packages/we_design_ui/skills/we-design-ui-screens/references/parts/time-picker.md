# Time picker: `WeTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`WeDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`WeNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`WeTimeField(…)`

- `required WeTimeOfDay? value`: The time; null while the field is not filled.
- `required ValueChanged<WeTimeOfDay?>? onChanged`: Called with the time once it is whole, or null when a part is taken away; null turns the field off.
- `bool showSeconds = false`: Whether it has seconds.
- `bool? alwaysUse24HourFormat`: Whether the hours go to 24; as the device has it when null.
- `String? labelText`: Its name, before what is in it.
- `String? helperText`: A line of help under it.
- `String? errorText`: What is wrong, in place of `helperText`.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: Its name for a screen reader, where no `labelText` shows one.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  WeTimeOfDay? reminder = const WeTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WeTimeField(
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
