# Resizable panels: `WeSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showWeSideSheet`](side-sheet.md) for details that come and go.
- [`WeTabBar`](tabs.md) for one view at a time.

## How it is made

`WeSplitView(…)`

- `required Widget first`: The pane at the reading start, or at the top.
- `required Widget second`: The other pane.
- `Axis axis = Axis.horizontal`: Which way the panes lie.
- `double? fraction`: The first pane's share, from 0 to 1; its own state when null.
- `double initialFraction = 0.5`: The first pane's share at first, while it keeps its own state.
- `ValueChanged<double>? onChanged`: Called with each new share.
- `double minFirst = 0`: The least room of the first pane.
- `double minSecond = 0`: The least room of the second.
- `String? semanticLabel`: What a screen reader calls the line between them.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: WeSplitView(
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
