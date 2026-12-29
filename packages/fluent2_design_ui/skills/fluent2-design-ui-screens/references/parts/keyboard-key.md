# Keyboard key: `Fluent2Kbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`Fluent2Kbd(keys)`

- `List<String> keys`: Each key's name; empty when `shortcut` names them.

`Fluent2Kbd.shortcut(…)`: The keys of `shortcut` (a `SingleActivator` or a `CharacterActivator`) as ui_core's `rawShortcutLabel` writes them: in the platform's order and the reader's words, "Ctrl+Shift+N", or Apple's symbols on macOS and iOS ("⇧ ⌘ N"). Also takes `MenuSerializableShortcut shortcut`. Without `keys`.

Used with it: [`Fluent2Button`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

class ResetCounter extends StatefulWidget {
  const ResetCounter({super.key});

  @override
  State<ResetCounter> createState() => _ResetCounterState();
}

class _ResetCounterState extends State<ResetCounter> {
  static const reset = SingleActivator(LogicalKeyboardKey.escape);
  int count = 0;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {reset: () => setState(() => count = 0)},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2Button(
          onPressed: () => setState(() => count++),
          child: Text('Count one'),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [Fluent2Kbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
