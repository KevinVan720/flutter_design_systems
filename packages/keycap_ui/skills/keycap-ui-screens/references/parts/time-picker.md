# Time picker: `KeycapTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`KeycapDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`KeycapStepper`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`KeycapTimePicker(…)`

- `required RawTimeOfDay? value`: The time chosen.
- `required ValueChanged<RawTimeOfDay>? onChanged`: Called with the time set; null turns it off.
- `String? labelText`: The label above it.
- `Widget? label`: The label as a widget, in place of `labelText`'s text.
- `Widget? helper`: Help as a widget, in place of `helperText`'s.
- `Widget? error`: What is wrong as a widget, in place of `errorText`'s.
- `String? hintText`: What the key says before a time is chosen; null says "Choose a time" in English and ui_core's `timePickerDialHelpText` in another language.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it.
- `String? semanticLabel`: Its name, for a screen reader, when there is no label.
- `int minuteStep = 5`: The minutes' step.
- `bool well = false`: Whether it lies in a well, as a form's text fields do, not on a key.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapTimePicker(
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
