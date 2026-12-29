# Time picker: `ClayTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ClayDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ClayNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ClayTimePicker(…)`

- `required ClayTime value`: The chosen time.
- `required ValueChanged<ClayTime>? onChanged`: A time chosen; null disables it.
- `int minuteInterval = 5`: The minutes it steps by.
- `String? semanticLabel`: What a screen reader calls it.
- `String? errorText`: What is wrong, under it, as a text field shows it: the pill takes the danger tint.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:clay_ui/clay_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const ClayTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClayTimePicker(
            semanticLabel: 'Reminder',
            value: reminder,
            onChanged: (next) => setState(() => reminder = next),
          ),
          const SizedBox(height: 12),
          Text(
            "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
          ),
        ],
      ),
    ),
  );
}
```
