# Keyboard key: `LedgerKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`LedgerKbd(keys, …)`

- `List<String> keys`: Each key's mark; none with a `shortcut`.
- `String? semanticLabel`: What a screen reader hears; null: the keys joined by spaces.

`LedgerKbd.shortcut(…)`: The keys of `shortcut` as the platform prints them, in ui_core's `rawShortcutKeys`: ⌘ K on macOS and iOS, Ctrl K elsewhere, the named keys in the reader's text; a screen reader hears them spelled out ("Command+K", `rawShortcutLabel`). Also takes `MenuSerializableShortcut shortcut`. Without `keys`.

Used with it: [`LedgerButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:ledger_ui/ledger_ui.dart';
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
        LedgerButton(
          Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [LedgerKbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
