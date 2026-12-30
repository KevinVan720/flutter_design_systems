# Time picker: `CivicTimeInput`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`CivicDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`CivicNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`CivicTimeInput(…)`

- `required RawTimeOfDay? value`: The time; null while it is not given.
- `required ValueChanged<RawTimeOfDay?>? onChanged`: Receives the time typed.
- `String? labelText`: Asks for the time.
- `String? helperText`: Gives an example (“For example, 9:30 AM”).
- `String? errorText`: The error text; null when there is no error.
- `bool? alwaysUse24HourFormat`: Asks for the hour from 0 to 23, with no AM or PM.
- `bool autofocus = false`

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:civic_ui/civic_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  RawTimeOfDay? reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicTimeInput(
        labelText: 'Reminder',
        alwaysUse24HourFormat: true,
        value: reminder,
        onChanged: (next) => setState(() => reminder = next),
      ),
      Text(switch (reminder) {
        null => 'No reminder set',
        final time =>
          'Reminder at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      }),
    ],
  );
}
```
