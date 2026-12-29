# Keyboard key: `ComicKbd`

A keyboard key label shows which key runs a command.

**Use it** beside the name of a command that has a shortcut.

## How it is made

`ComicKbd(keys)`

- `List<String> keys`: The keys, in the order they're held; empty for `ComicKbd.shortcut`, whose keys come from `shortcut`.

`ComicKbd.shortcut(…)`: Creates a `ComicKbd` for the keys of `shortcut`: ui_core's `rawShortcutKeys`, spelled in words on every platform (Ctrl, Shift, Command, Enter), as Comic's surfaces draw none of Apple's ⌃ ⌥ ⇧ ⌘ ↵. Also takes `MenuSerializableShortcut shortcut`. Without `keys`.

Used with it: [`ComicButton`](button.md).

## Reset a counter

Activate Count one a few times. With focus still in the example, press Escape to reset the count.

```dart
import 'package:comic_ui/comic_ui.dart';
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
        ComicButton(
          child: Text('Count one'),
          onPressed: () => setState(() => count++),
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [ComicKbd.shortcut(reset), Text('Reset count')],
        ),
        const SizedBox(height: 12),
        Text('Count: $count'),
      ],
    ),
  );
}
```
