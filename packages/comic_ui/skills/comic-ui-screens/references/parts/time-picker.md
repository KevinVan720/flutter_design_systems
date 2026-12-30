# Time picker: `ComicTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ComicDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ComicNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ComicTimePicker(…)`

- `ComicTime? value`: Hour and minute of the reminder.
- `ValueChanged<ComicTime>? onChanged`: Receives the updated reminder time.
- `String? errorText`: The error text under it.
- `int minuteStep = 1`: The minutes from one choice to the next, such as 15.
- `bool? use24hFormat`: Whether it uses a 24-hour clock; null follows the platform.
- `String? hourLabel`: The label of the hour; "Hour" in the app's language when null.
- `String? minuteLabel`: The label of the minute; "Minute" in the app's language when null.
- `String? periodLabel`: The label of AM and PM; one in the app's language when null.

## Its pieces

`ComicTime(hour, minute)`

- `int hour`: The hour, from 0 to 23.
- `int minute`: The minute, from 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:comic_ui/comic_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const ComicTime(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ComicTimePicker(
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
