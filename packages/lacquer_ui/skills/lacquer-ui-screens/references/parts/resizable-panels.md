# Resizable panels: `LacquerSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showLacquerSideSheet`](side-sheet.md) for details that come and go.
- [`LacquerTabBar`](tabs.md) for one view at a time.

## How it is made

`LacquerSplitView(…)`

- `required Widget first`: The start (or top) pane.
- `required Widget second`: The end (or bottom) pane.
- `Axis axis = Axis.horizontal`: Which way the panes lie.
- `double initialFraction = 0.5`: The first pane's share at first.
- `double minFirst = 120`: The first pane's least extent.
- `double minSecond = 120`: The second pane's least extent.
- `ValueChanged<double>? onChanged`: The first pane's share as it moves.
- `String? semanticLabel`: What a screen reader calls the line; null: "Resize".

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: LacquerSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
