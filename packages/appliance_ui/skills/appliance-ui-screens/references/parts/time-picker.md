# Time picker: `ApplianceTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ApplianceDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ApplianceStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ApplianceTimePicker(…)`

- `required RawTimeOfDay value`: Hour and minute of the reminder.
- `required ValueChanged<RawTimeOfDay>? onChanged`: Receives the updated reminder time.
- `int minuteStep = 5`: How far a minute's key or arrow moves it.
- `bool? twentyFourHour`: Whether the hours run 0 to 23; otherwise 1 to 12 with a key for the afternoon.
- `String? semanticLabel`: The picker's name for a screen reader; null leaves it to the field round it (`ApplianceField`'s label).
- `String? errorText`: What is wrong with the time, under the picker beside a red lamp, as a text field shows it; each figure says it is invalid.

## Set a reminder time

Move the reminder from 09:30 to another time. Some looks present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const RawTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ApplianceTimePicker(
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
