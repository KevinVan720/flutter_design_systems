# Resizable panels: `Fluent2Resizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`Fluent2Sheet`](side-sheet.md) for details that come and go.
- [`Fluent2TabList`](tabs.md) for one view at a time.

## How it is made

`Fluent2Resizable(…)`

- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `required Widget first`: The pane at the start, or the top.
- `required Widget second`: The pane at the end, or the bottom.
- `Axis axis = Axis.horizontal`: Side by side, or one over the other.
- `double initialFraction = .5`: The first pane's share at the start.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `ValueChanged<double>? onChanged`: Told the first pane's share as it moves.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: Fluent2Resizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
