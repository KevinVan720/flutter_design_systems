# Switch: `CyberdeckSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`CyberdeckCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`CyberdeckRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`CyberdeckSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null turns it off.
- `String? semanticLabel`: What a screen reader calls it.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSwitch(
          semanticLabel: 'Reminders',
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
