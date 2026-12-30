# Resizable panels: `KeycapSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showKeycapSideSheet`](side-sheet.md) for details that come and go.
- [`KeycapTabBar`](tabs.md) for one view at a time.

## How it is made

`KeycapSplitView(…)`

- `required Widget first`: The first pane.
- `required Widget second`: The second.
- `Axis axis = Axis.horizontal`: Side by side (horizontal) or stacked.
- `double? fraction`: The share of the first pane, from 0 to 1; null keeps it inside.
- `double initialFraction = 0.4`: Its share to start.
- `ValueChanged<double>? onChanged`: Called with the new share.
- `double minFirst = 200`: The first pane's least extent.
- `double minSecond = 280`: The second's.
- `String? semanticLabel`: The seam's name, for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: KeycapSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
