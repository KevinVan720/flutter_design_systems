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
- `Widget? label`: The label as a widget, drawn in its place; it wins over `labelText`, which stays what a screen reader hears when given.
- `String? hintText`: What the box says while `value` is null.
- `Widget? hint`: The hint as a widget, drawn in its place; it wins over `hintText`.
- `String? helperText`: Supporting text under the box; an error takes their place.
- `Widget? helper`: The helper as a widget, drawn under the box in its place; it wins over `helperText`.
- `String? errorText`: What is wrong, under the box after the warning sign, the box's edge heavier.
- `Widget? error`: The error as a widget, drawn under the box in its place and putting the field in its error state; it wins over `errorText`.
- `String? semanticLabel`: The name a screen reader speaks when there is no `labelText`.
- `FormFieldValidator<RetroDesktopTime>? validator`: Checks `value` in the `RawForm` above; it is given the time shown, or null.
- `FormFieldSetter<RetroDesktopTime>? onSaved`: Called with the time shown when the `RawForm` above saves.
- `AutovalidateMode? autovalidateMode`: When `validator` runs before the form is submitted; null: as the form says.
- `FocusNode? focusNode`: Optional externally owned focus.
- `bool autofocus = false`: Requests focus when mounted.

## Its pieces

`RetroDesktopTime(hour, minute)`

- `int hour`: The hour of the day, from 0 through 23.
- `int minute`: The minute of the hour, from 0 through 59.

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
