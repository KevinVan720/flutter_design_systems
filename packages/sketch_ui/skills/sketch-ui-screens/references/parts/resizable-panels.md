# Resizable panels: `SketchSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showSketchSideSheet`](side-sheet.md) for details that come and go.
- [`SketchTabBar`](tabs.md) for one view at a time.

## How it is made

`SketchSplitView(…)`

- `required Widget first`: The start (or top) pane.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Which way the panes are laid out.
- `double initialFraction = 0.5`: Where the line starts, 0 to 1.
- `double minFirst = 120`: The first pane's least size.
- `double minSecond = 120`: The second pane's least size.
- `ValueChanged<double>? onChanged`: Called as the line moves.
- `String? semanticLabel`: What a screen reader calls the line; null: the app's localized text.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: SketchSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
