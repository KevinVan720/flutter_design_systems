# Time picker: `MinimalTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`MinimalDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`MinimalNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`MinimalTimePicker(…)`

- `required String labelText`: What it picks.
- `required DateTime value`: Hour and minute of the reminder.
- `ValueChanged<DateTime>? onChanged`: Receives the updated reminder time.
- `bool wheel = false`: Stand the hour and minute columns on the page rather than a row that opens them.
- `bool use24HourFormat = true`: Whether it prints the 24-hour clock.
- `bool confirmSelection = false`: Raise the columns in a sheet that commits only on Done at every width; under `MinimalLayout.compact` they always open in it.
- `Widget? icon`: A glyph before the row's label.
- `String? errorText`: What is wrong, under the picker in the destructive colour, as `MinimalDatePicker.errorText` prints it.
- `bool invalid = false`: Whether the time is wrong with no message of its own, as `MinimalDatePicker.invalid`.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = DateTime(2026, 11, 12, 9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MinimalTimePicker(
            labelText: 'Reminder',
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
