# Resizable panels: `TermSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`TermSideSheet`](side-sheet.md) for details that come and go.
- [`TermTabBar`](tabs.md) for one view at a time.

## How it is made

`TermSplitView(…)`

- `required Widget first`: The pane on the reading-start side.
- `required Widget second`: The pane beyond the divider.
- `Axis axis = Axis.horizontal`: Whether they are side by side or below each other.
- `double? fraction`: Controls the fraction of the extent given to the first pane.
- `double initialFraction = 0.5`: Sets the first pane’s starting fraction when uncontrolled.
- `ValueChanged<double>? onChanged`: Receives the new split fraction.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `String? semanticLabel`: The name of the line for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: TermSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
