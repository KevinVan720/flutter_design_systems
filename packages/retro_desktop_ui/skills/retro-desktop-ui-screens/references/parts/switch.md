# Switch: `RetroDesktopSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`RetroDesktopCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`RetroDesktopRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`RetroDesktopSwitch(…)`

- `required bool value`: Whether reminders are on.
- `ValueChanged<bool>? onChanged`: Applies the new setting immediately.
- `String? semanticLabel`: Names the setting in both states.
- `FocusNode? focusNode`
- `bool autofocus = false`: Whether this input requests focus when first mounted.

Used with it: [`RetroDesktopSurface`](page.md).

## Set reminders

Turn reminders on, then off. The message below the switch shows the current setting.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSwitch(
            semanticLabel: 'Reminders',
            value: reminders,
            onChanged: (next) => setState(() => reminders = next),
          ),
          const SizedBox(height: 12),
          Text(reminders ? 'Reminders on' : 'Reminders off'),
        ],
      ),
    ),
  );
}
```
