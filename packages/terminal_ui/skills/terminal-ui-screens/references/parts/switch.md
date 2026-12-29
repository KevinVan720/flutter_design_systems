# Switch: `TermSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`TermCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`TermRadio`](radio-group.md) for a setting with more than two answers.

## How it is made

`TermSwitch(…)`

- `required bool value`: Whether reminders are on.
- `required ValueChanged<bool>? onChanged`: Applies the new setting immediately.
- `Widget? label`: Names the setting in both states.
- `String? semanticLabel`: What a screen reader calls it in place of `label`: for a control whose text stands elsewhere on the line, such as a config file's key.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermSwitch(
          label: Text('Reminders'),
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
