# Resizable panels: `AntSplitter`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showAntDrawer`](side-sheet.md) for details that come and go.
- [`AntTabs`](tabs.md) for one view at a time.

## How it is made

`AntSplitter(…)`

- `required Widget first`: The pane before the line.
- `required Widget second`: The pane after it.
- `Axis axis = Axis.horizontal`: Beside one another, or one over the other.
- `double? fraction`: How much of the room the first has, from 0 to 1; its own state when null.
- `double initialFraction = 0.5`: How much it has at first, where `fraction` is null.
- `ValueChanged<double>? onChanged`: Called with the first pane's share while the line is dragged.
- `double minFirst = 0`: The least width or height of the first.
- `double minSecond = 0`: The least width or height of the second.
- `String? semanticLabel`: What a screen reader calls the line.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AntSplitter(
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
