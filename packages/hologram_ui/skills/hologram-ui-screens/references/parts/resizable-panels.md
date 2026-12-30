# Resizable panels: `HologramSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showHologramSideSheet`](side-sheet.md) for details that come and go.
- [`HologramTabs`](tabs.md) for one view at a time.

## How it is made

`HologramSplitView(…)`

- `required Widget first`: The first pane.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Which way the panes lie.
- `double? fraction`: The share of the first area, when the app remembers it; null leaves it to the component.
- `double initialFraction = 0.5`: The first pane's share at first, when it keeps it.
- `ValueChanged<double>? onChanged`: Called with the share while the line moves.
- `double minFirst = 0`: The least the first pane is.
- `double minSecond = 0`: The least the second pane is.
- `String? semanticLabel`: What a screen reader calls the divider.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: HologramSplitView(
        semanticLabel: 'Pane divider',
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
