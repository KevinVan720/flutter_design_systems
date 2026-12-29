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
- `String? errorText`: What is wrong, under the wheels, as a text field shows it: its wheels takes the danger ink and says it is invalid.
- `int minuteStep = 1`: Minute increments; must divide 60.
- `bool? use24hFormat`: Uses 24 hours without a period menu; null follows the platform's setting (`MediaQuery.alwaysUse24HourFormatOf`).
- `String? hourLabel`: Overrides the localized hour label.
- `String? minuteLabel`: Overrides the localized minute label.
- `String? periodLabel`: Overrides the localized period label.

## Its pieces

`ComicTime(hour, minute)`

- `int hour`: Hour, 0 through 23.
- `int minute`: Minute, 0 through 59.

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
