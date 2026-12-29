# Resizable panels: `BrutalSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showBrutalSideSheet`](side-sheet.md) for details that come and go.
- [`BrutalTabBar`](tabs.md) for one view at a time.

## How it is made

`BrutalSplitView(…)`

- `required Widget first`: Supplies the first pane in reading order.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Which way the panes lie.
- `double initialFraction = 0.5`: The first pane's share to start with.
- `double minFirst = 120`: The minimum extent of the first pane.
- `double minSecond = 120`: The minimum extent of the second pane.
- `ValueChanged<double>? onChanged`: Called with the first pane's share as it moves.
- `String? semanticLabel`: What a screen reader calls the divider.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: BrutalSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
