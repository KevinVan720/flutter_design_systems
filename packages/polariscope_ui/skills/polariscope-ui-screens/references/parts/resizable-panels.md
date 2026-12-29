# Resizable panels: `PolariscopeSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showPolariscopeSideSheet`](side-sheet.md) for details that come and go.
- [`PolariscopeTabBar`](tabs.md) for one view at a time.

## How it is made

`PolariscopeSplitView(…)`

- `required Widget first`: The first pane: the start one, or the top one.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: The way the panes lie.
- `double? fraction`: The first pane's share, when the caller holds it.
- `double initialFraction = 0.5`: The first pane's share to begin with.
- `ValueChanged<double>? onChanged`: Called with each new share.
- `double minFirst = 0`: The least the first pane keeps, in logical pixels.
- `double minSecond = 0`: The least the second pane keeps.
- `String? semanticLabel`: What a screen reader calls the divider.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: PolariscopeSplitView(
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
