# Time picker: `GlossTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`GlossDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`GlossStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`GlossTimePicker(…)`

- `String? errorText`: What is wrong with the time, said and drawn under it in the danger colour, its well holding the ruby gel as a wrong field's does; null when nothing is.
- `required GlossTime value`: Hour and minute of the reminder.
- `required ValueChanged<GlossTime>? onChanged`: Receives the updated reminder time.
- `int minuteInterval = 5`: The minutes it steps by.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`GlossTime(…)`

- `required int hour`: The hour, 0 to 23.
- `required int minute`: The minute, 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const GlossTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlossTimePicker(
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
