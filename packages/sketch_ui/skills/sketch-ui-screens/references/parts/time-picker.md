# Time picker: `SketchTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`SketchDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`SketchNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`SketchTimeField(…)`

- `required SketchTime? value`: The time; null is empty.
- `required ValueChanged<SketchTime?>? onChanged`: Called with the new time; null turns it off.
- `String? labelText`: The label above it.
- `Widget? label`: What the field is, drawn over it in place of `labelText`.
- `String? helperText`: Help under it.
- `Widget? helper`: Help under it, in place of `helperText`.
- `String? errorText`: What is wrong, under it.
- `Widget? error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `bool? alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `String? semanticLabel`: What a screen reader calls it when there is no `labelText`.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  SketchTime? reminder = const SketchTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchTimeField(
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
