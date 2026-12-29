# Switch: `LacquerSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`LacquerCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`LacquerRadio`](radio-group.md) for a setting with more than two answers.

## How it is made

`LacquerSwitch(…)`

- `required bool value`: On or off.
- `required ValueChanged<bool>? onChanged`: Called with the next value; null turns it off.
- `String? semanticLabel`: Its name, for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSwitch(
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
