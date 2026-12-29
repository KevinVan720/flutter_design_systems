# Keyboard key: `RetroDesktopKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`RetroDesktopKbd(keys)`

- `String keys`: Escape key shown beside the reset command.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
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
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: CallbackShortcuts(
      bindings: {reset: () => setState(() => count = 0)},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopButton(
            Text('Count one'),
            onPressed: () => setState(() => count++),
          ),
          const SizedBox(height: 12),
          const Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [RetroDesktopKbd('Esc'), Text('Reset count')],
          ),
          const SizedBox(height: 12),
          Text('Count: $count'),
        ],
      ),
    ),
  );
}
```
