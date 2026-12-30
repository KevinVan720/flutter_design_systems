# Switch: `AuroraSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`AuroraCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`AuroraRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`AuroraSwitch(…)`

- `required bool value`: Whether the switch is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value. Null disables the switch.
- `Widget? label`: The text beside the switch. Pressing it turns the switch as well.
- `String? semanticLabel`: The name of the switch for a screen reader, when there is no label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SetReminders extends StatefulWidget {
  const SetReminders({super.key});
  @override
  State<SetReminders> createState() => _SetRemindersState();
}

class _SetRemindersState extends State<SetReminders> {
  bool reminders = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AuroraSwitch(
          label: const Text('Reminders'),
          value: reminders,
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}
```
