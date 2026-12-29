# Resizable panels: `GlossSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showGlossSideSheet`](side-sheet.md) for details that come and go.
- [`GlossTabBar`](tabs.md) for one view at a time.

## How it is made

`GlossSplitView(…)`

- `required Widget first`: The first pane (the start, or the top).
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Side by side (horizontal) or stacked.
- `double initialFraction = 0.5`: The first pane's share to begin with.
- `double minFirst = 120`: The minimum extent of the first pane.
- `double minSecond = 120`: The minimum extent of the second pane.
- `ValueChanged<double>? onChanged`: The first pane's new share.
- `String? semanticLabel`: Names the component for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: GlossSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
