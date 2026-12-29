# Resizable panels: `NeumorphicResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showNeumorphicSheet`](side-sheet.md) for details that come and go.
- [`NeumorphicTabBar`](tabs.md) for one view at a time.

## How it is made

`NeumorphicResizable(…)`

- `required Widget first`: The panel at the start (or the top).
- `required Widget second`: The panel at the end (or the bottom).
- `Axis axis = Axis.horizontal`: Side by side, or one over the other.
- `double initialFraction = .5`: The first panel's share at the start.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `ValueChanged<double>? onChanged`: Called with the first panel's share as it moves.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the knob takes focus when it first shows.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: NeumorphicResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
