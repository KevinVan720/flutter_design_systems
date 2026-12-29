# Resizable panels: `ExpressiveResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`ExpressiveSheet.show`](side-sheet.md) for details that come and go.
- [`ExpressiveTabBar`](tabs.md) for one view at a time.

## How it is made

`ExpressiveResizable(…)`

- `required Widget first`: The start (or top) pane.
- `required Widget second`: The end (or bottom) pane.
- `Axis axis = Axis.horizontal`: Side by side (Axis.horizontal) or stacked.
- `double? fraction`: The first pane's share of the space, when the parent holds it.
- `double initialFraction = 0.5`: The first pane's share to start with, when fraction is null.
- `ValueChanged<double>? onChanged`: Each new share.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the drag handle takes focus when first built.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ExpressiveResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
