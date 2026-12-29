# Time picker: `HologramTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`HologramDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`HologramNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`HologramTimeField(…)`

- `required HologramTime? value`: The time, a `HologramTime`; null is empty.
- `required ValueChanged<HologramTime?>? onChanged`: Called with the new time; null turns it off.
- `String? labelText`: What it asks for, over it.
- `String? helperText`: Help under it.
- `String? errorText`: What is wrong, under it, in place of `helperText`.
- `bool required = false`: Whether a time is required: a star after the label, and said.
- `bool? alwaysUse24HourFormat`: Whether the clock runs to 24; null follows the platform.
- `String? semanticLabel`: What a screen reader calls it when there is no `labelText`.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});

  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const HologramTime(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HologramTimeField(
            labelText: 'Reminder',
            value: reminder,
            onChanged: (next) {
              if (next != null) setState(() => reminder = next);
            },
          ),
          const SizedBox(height: 12),
          // On the same clock as the field.
          Text(
            'Reminder: ${RawWidgetsLocalizations.of(context).formatTimeOfDay(reminder, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
          ),
        ],
      ),
    ),
  );
}
```
