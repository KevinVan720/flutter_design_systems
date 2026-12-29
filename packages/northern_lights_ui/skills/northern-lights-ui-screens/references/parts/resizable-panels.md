# Resizable panels: `AuroraSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showAuroraSideSheet`](side-sheet.md) for details that come and go.
- [`AuroraTabBar`](tabs.md) for one view at a time.

## How it is made

`AuroraSplitView(…)`

- `required Widget first`: The first pane, at the start or at the top.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Whether the panes are side by side or one above the other.
- `double? fraction`: The first pane's share of the space, when your code keeps it.
- `double initialFraction = 0.5`: The first pane's share at the beginning.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share as the divider moves.
- `double minFirst = 0`: The smallest size of the first pane, in logical pixels.
- `double minSecond = 0`: The smallest size of the second pane, in logical pixels.
- `String? semanticLabel`: The name of the divider, for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: AuroraSplitView(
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
