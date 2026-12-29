# Resizable panels: `PixelSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showPixelSideSheet`](side-sheet.md) for details that come and go.
- [`PixelTabBar`](tabs.md) for one view at a time.

## How it is made

`PixelSplitView(…)`

- `required Widget first`: The first pane.
- `required Widget second`: The second.
- `Axis axis = Axis.horizontal`: Side by side (horizontal) or stacked.
- `double? fraction`: The first pane's share, when the caller keeps it.
- `double initialFraction = 0.5`: Its share to start.
- `ValueChanged<double>? onChanged`: Called with the new share.
- `double minFirst = 0`: The first pane's least extent.
- `double minSecond = 0`: The second's.
- `String? semanticLabel`: The seam's name, for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: PixelSplitView(
        semanticLabel: 'Files and notes',
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
