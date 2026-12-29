# Switch: `LedgerSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`LedgerCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`LedgerRadio`](radio-group.md) for a setting with more than two answers.

## How it is made

`LedgerSwitch(…)`

- `required bool value`: Whether reminders are on.
- `required ValueChanged<bool>? onChanged`: Applies the new setting immediately.
- `String? semanticLabel`: Names the setting in both states.
- `FocusNode? focusNode`: The switch's focus; the switch makes its own when none is given, and never disposes one it was given.
- `bool autofocus = false`: Whether the switch takes the focus when it first stands.

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
        LedgerSwitch(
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
