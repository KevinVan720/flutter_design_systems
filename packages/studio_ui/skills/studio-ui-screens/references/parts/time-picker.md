# Time picker: `StudioTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`StudioDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`StudioStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`StudioTimePicker(…)`

- `required StudioTime value`: Hour and minute of the reminder.
- `required ValueChanged<StudioTime>? onChanged`: Receives the updated reminder time.
- `int minuteInterval = 5`: The minutes' step.
- `String? semanticLabel`: What a screen reader calls it; each drum adds its own word, "Hour" or "Minute" in the reader's language.
- `String? errorText`: What is wrong, under the picker beside a lit lamp, as under a text field; the window's rim lights in the danger colour and the picker is heard as invalid.
- `Widget? error`: What is wrong as a widget, in `errorText`'s place (the widget wins); it marks the picker invalid.

## Its pieces

`StudioTime(…)`

- `required int hour`: 0 to 23.
- `required int minute`: 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:studio_ui/studio_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const StudioTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StudioTimePicker(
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
