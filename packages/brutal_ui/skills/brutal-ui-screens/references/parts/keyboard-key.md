# Keyboard key: `BrutalKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`BrutalKbd(keys, …)`

- `List<String> keys`: The keys, in the order they are held; empty for `BrutalKbd.shortcut`.
- `String? semanticLabel`: The name for a screen reader.

`BrutalKbd.shortcut(…)`: The caps of `activator`'s keys (a `SingleActivator` or a `CharacterActivator`), as Flutter's own menus print them. Also takes `MenuSerializableShortcut activator`. Without `keys`.

Used with it: [`BrutalButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:brutal_ui/brutal_ui.dart';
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
        BrutalButton(
          child: Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [BrutalKbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
