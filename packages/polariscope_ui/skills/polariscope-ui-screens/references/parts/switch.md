# Switch: `PolariscopeSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`PolariscopeCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`PolariscopeRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`PolariscopeSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Receives the next value; null turns it off.
- `Widget? label`: Words beside the switch, one target with it.
- `String? semanticLabel`: Names the switch for a screen reader when it has no label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSwitch(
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
