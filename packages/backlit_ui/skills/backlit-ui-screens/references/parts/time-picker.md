# Time picker: `BacklitTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`BacklitDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`BacklitNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`BacklitTimeField(…)`

- `required BacklitTimeOfDay? value`: The time.
- `required ValueChanged<BacklitTimeOfDay?>? onChanged`: Called with each new time, or null when it is cleared; null disables it.
- `bool showSeconds = false`: Whether it takes seconds.
- `bool? alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `String? labelText`: The words over it.
- `String? helperText`: Help under it.
- `String? errorText`: An error under it.
- `bool required = false`: Whether it has to be filled in.
- `String? semanticLabel`: What a screen reader calls it; `labelText` when null.

## Set a reminder time

Move the reminder from 09:30 to another time. Some looks present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  BacklitTimeOfDay? reminder = const BacklitTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BacklitTimeField(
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
