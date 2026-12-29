# Time picker: `CyberdeckTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`CyberdeckDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`CyberdeckNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`CyberdeckTimePicker(…)`

- `required RawTimeOfDay? value`: Current time of day, or null.
- `required ValueChanged<RawTimeOfDay?>? onChanged`: Called when the time updates; null disables input.
- `String? labelText`: Optional label above the field.
- `Widget? label`: The label above the field, any widget, in place of `labelText`.
- `bool? alwaysUse24HourFormat`: Overrides 12/24-hour clock display.
- `String? errorText`: What is wrong, under the field; it draws the field in error and says it is invalid.

## Set a reminder time

Move the reminder from 09:30 to another time. Some looks present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
          CyberdeckTimePicker(
            labelText: 'Reminder',
            value: reminder,
            onChanged: (next) {
              if (next != null) setState(() => reminder = next);
            },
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
