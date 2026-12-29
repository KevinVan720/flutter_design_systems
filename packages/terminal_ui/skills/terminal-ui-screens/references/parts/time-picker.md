# Time picker: `TermTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`TermDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`TermNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`TermTimeField(…)`

- `required TermTime? value`: Selected reminder time.
- `required ValueChanged<TermTime>? onChanged`: Receives the parsed time, or null for an incomplete value.
- `String? labelText`: Names the time entry.
- `String? helperText = _timeHelp`: Help under the frame; by default the times it takes and, where keys are shown (`termKeysShown`), the keys that step it, `00:00–23:59 · ↑↓`, in the reader's digits.
- `Widget? label`: The label as a widget, in place of `labelText`'s text (see `TermTextField.label`).
- `Widget? helper`: The help as a widget, in place of `helperText`.
- `int step = 15`: How many minutes an arrow steps it.
- `String? errorText`: What is wrong with the time, in the frame's bottom line after a `✗`, as `TermTextField.errorText`.

## Its pieces

`TermTime(…)`

- `required int hour`: The hour, from 0 to 23.
- `required int minute`: The minute, from 0 to 59.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  TermTime? reminder = const TermTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermTimeField(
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
