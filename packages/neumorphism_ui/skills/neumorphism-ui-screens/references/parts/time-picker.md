# Time picker: `NeumorphicTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`NeumorphicDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`NeumorphicNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`NeumorphicTimePicker(…)`

- `NeumorphicTime? value`: Hour and minute of the reminder.
- `ValueChanged<NeumorphicTime>? onChanged`: Receives the updated reminder time.
- `int minuteStep = 5`: The interval between selectable minutes.
- `bool? twentyFour`: Whether to use 24-hour time; null follows the media query.
- `String? hourLabel`: An optional localized label for the hour group.
- `String? minuteLabel`: An optional localized label for the minute group.
- `String? periodLabel`: An optional localized label for the AM/PM group.
- `String? errorText`: What is wrong, said under the picker as a field says it: the look's error mark leads the words, and a screen reader hears the picker as invalid, the words as its hint.

## Its pieces

`NeumorphicTime(hour, minute)`

- `int hour`: The hour in the 24-hour range 0 through 23.
- `int minute`: The minute in the range 0 through 59.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const NeumorphicTime(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeumorphicTimePicker(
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
