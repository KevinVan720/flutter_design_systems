# Time picker: `StreamlineTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`StreamlineDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`StreamlineNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`StreamlineTimePicker(…)`

- `required StreamlineTimeOfDay? value`: The chosen time.
- `required ValueChanged<StreamlineTimeOfDay>? onChanged`: Called with the time chosen; null turns it off.
- `String? label`: The words above the window.
- `String? hintText`: Shown while no time is chosen.
- `String? helperText`: Help below the window.
- `String? errorText`: An error below the window, in place of `helperText`.
- `int minuteStep = 1`: The minutes between two rows of the minutes' drum; it divides 60.
- `bool? alwaysUse24HourFormat`: Whether it keeps a 24-hour clock; the system's choice when null.
- `FocusNode? focusNode`: The focus node.

Used with it: [`StreamlineTimeField`](rows-and-forms.md).

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  StreamlineTimeOfDay? reminder = const StreamlineTimeOfDay(
    hour: 9,
    minute: 30,
  );

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamlineTimeField(
          label: 'Reminder',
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
