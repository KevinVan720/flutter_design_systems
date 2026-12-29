# Time picker: `ExpressiveTimePicker`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`ExpressiveDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`ExpressiveNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`ExpressiveTimePicker(…)`

- `required ExpressiveTimePickerController controller`: Holds the selected hour and minute.
- `bool vibrant = false`: Whether it is the vibrant picker.
- `ExpressiveTimePickerLayout? layout`: Chooses the dial layout.
- `bool autoSwitchToMinute = true`: Whether a chosen hour moves the dial on to the minutes (Compose turns it off for screen-reader use).
- `String? errorText`: What is wrong, under the picker in the error colour, as an `ExpressiveFormField` writes it, and said with the picker as its hint.

## Its pieces

`ExpressiveTimeInput(…)`

- `required ExpressiveTimePickerController controller`: The time it edits.
- `bool vibrant = false`: Whether it wears the vibrant fields (`TimeInput(shapes = …)`).

`ExpressiveTimePickerController(…)`

- `int hour = 0`
- `int minute = 0`
- `bool is24Hour = false`

`ExpressiveTimePickerLayout`: `vertical`, `horizontal`

`ExpressiveTimePickerMode`: `dial`, `input`, `scroll`

`ExpressiveTimePickerModeToggle(…)`

- `required ExpressiveTimePickerMode mode`: The mode shown.
- `required ValueChanged<ExpressiveTimePickerMode> onChanged`: Called with the mode to switch to.
- `bool scroll = false`: Whether the other mode is the scroll fields rather than the dial.
- `FocusNode? focusNode`: The toggle's focus node; one is made when null.
- `bool autofocus = false`: Whether the toggle takes focus when first built.

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  final reminder = ExpressiveTimePickerController(hour: 9, minute: 30);
  var mode = ExpressiveTimePickerMode.dial;

  @override
  void dispose() {
    reminder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveTimePickerModeToggle(
            mode: mode,
            onChanged: (next) => setState(() => mode = next),
          ),
          if (mode == ExpressiveTimePickerMode.input)
            ExpressiveTimeInput(controller: reminder)
          else
            ExpressiveTimePicker(controller: reminder),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: reminder,
            builder: (context, _) => Text(
              "Reminder: ${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}",
            ),
          ),
        ],
      ),
    ),
  );
}
```
