# Keyboard key: `NeumorphicKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`NeumorphicKbd(keys, …)`

- `List<String> keys`: Escape key shown beside the reset command.
- `String? semanticLabel`: What a screen reader hears; null: the keys joined by plus.

Used with it: [`NeumorphicButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';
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
        NeumorphicButton(
          child: Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            NeumorphicKbd(['Esc']),
            Text('Reset count'),
          ],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
