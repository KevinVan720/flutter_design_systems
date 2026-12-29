# Time picker: `SpectrumTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`SpectrumDatePicker`](date-time-picker.md) for a time on a certain day.
- [`SpectrumNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`SpectrumTimeField(…)`

- `required SpectrumTimeOfDay? value`: The chosen time.
- `required ValueChanged<SpectrumTimeOfDay?>? onChanged`: Called with the new time, or null when it is cleared. Null disables the field.
- `bool showSeconds = false`: Whether to show seconds as well.
- `bool? alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.
- `String? labelText`: The label above the field.
- `String? helperText`: Help under the field.
- `String? errorText`: An error message under the field. The outline turns red.
- `bool required = false`: Whether it has to be filled in.
- `SpectrumSize? size`: How large it is; its form's size when null, and medium outside one.
- `String? semanticLabel`: The name of the field, for a screen reader. By default the label.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  SpectrumTimeOfDay? reminder = const SpectrumTimeOfDay(hour: 9, minute: 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpectrumTimeField(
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
