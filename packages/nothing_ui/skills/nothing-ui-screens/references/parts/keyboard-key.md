# Keyboard key: `NothingKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`NothingKbd(label, …)`

- `String label`: What stands on the key.
- `String? semanticLabel`: The name of the key for a screen reader, when the label is a sign such as ⌘.

Used with it: [`NothingButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingButton(
          onPressed: () => setState(() => count++),
          child: const Text('Count one'),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [const NothingKbd('Esc'), const Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
