# Resizable panels: `CivicSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showCivicSideSheet`](side-sheet.md) for details that come and go.
- [`CivicTabBar`](tabs.md) for one view at a time.

## How it is made

`CivicSplitView(…)`

- `required Widget first`: The pane at the start.
- `required Widget second`: The pane at the end.
- `Axis axis = Axis.horizontal`: Whether the panes stand side by side (horizontal) or stacked.
- `double? fraction`: The first pane's share of the space; null: the view's own, from `initialFraction`.
- `double initialFraction = 0.5`: The share of the width the first pane starts with.
- `ValueChanged<double>? onChanged`: Called with the first pane's share as the divider moves.
- `double minFirst = 0`: The first pane’s least width.
- `double minSecond = 0`: The second pane’s least width.
- `String? semanticLabel`: Names the divider for a screen reader.
- `FocusNode? focusNode`
- `bool showSecond = false`: Whether, in less than 600 of space, the view shows `second` rather than `first`.
- `VoidCallback? onBack`: Called by the back link over `second` in less than 600 of space (the caller sets `showSecond` false); null: no back link.
- `String? backLabel`: The back link's words; null: "Back" in the reader's language.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:civic_ui/civic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 140,
    child: CivicSplitView(
      semanticLabel: 'Files and Notes',
      minFirst: 120,
      minSecond: 120,
      first: const Padding(padding: EdgeInsets.all(16), child: Text('Files')),
      second: const Padding(padding: EdgeInsets.all(16), child: Text('Notes')),
    ),
  );
}
```
