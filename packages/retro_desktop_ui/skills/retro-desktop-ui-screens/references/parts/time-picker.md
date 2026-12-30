# Time picker: `RetroDesktopTimeField`

A time picker takes a time of day.

**Use it** for a time without a date, such as a daily reminder.

**Use instead:**

- [`RetroDesktopDateTimePicker`](date-time-picker.md) for a time on a certain day.
- [`RetroDesktopNumberField`](number-field.md) for a length of time, such as 45 minutes.

## How it is made

`RetroDesktopTimeField(…)`

- `required RetroDesktopTime? value`: Hour and minute of the reminder.
- `ValueChanged<RetroDesktopTime>? onChanged`: Receives the time chosen in the clock dialog; null turns the field off.
- `bool? use24Hour`: Whether the field and its dialog run to 24 hours; null follows the device.
- `String? labelText`: The label above the field, and its spoken name.
- `Widget? label`: A widget in place of `labelText`.
- `String? hintText`: Shown while no time is chosen; null says "Choose a time" in the app's language.
- `Widget? hint`: A widget in place of `hintText`.
- `String? helperText`: The help text under it.
- `Widget? helper`: A widget in place of `helperText`.
- `String? errorText`: The error text under it, in place of `helperText` and before that of the `validator`.
- `Widget? error`: A widget in place of `errorText`.
- `String? semanticLabel`: The name for a screen reader, for a field without a `labelText`.
- `FormFieldValidator<RetroDesktopTime>? validator`: Checks the time in a form and returns an error text, or null when it is right.
- `FormFieldSetter<RetroDesktopTime>? onSaved`: Called with the time when the form is saved.
- `AutovalidateMode? autovalidateMode`: When `validator` is called before the form is sent; null follows the form.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`RetroDesktopTime(hour, minute)`

- `int hour`: The hour, from 0 to 23.
- `int minute`: The minute, from 0 to 59.

Used with it: [`RetroDesktopSurface`](page.md).

## Set a reminder time

Move the reminder from 09:30 to another time. Some design systems present the hour and minute inline, while others open a picker from the displayed time.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class SetReminder extends StatefulWidget {
  const SetReminder({super.key});
  @override
  State<SetReminder> createState() => _SetReminderState();
}

class _SetReminderState extends State<SetReminder> {
  var reminder = const RetroDesktopTime(9, 30);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopTimeField(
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
    ),
  );
}
```
