# Resizable panels: `MinimalResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showMinimalSheet`](side-sheet.md) for details that come and go.
- [`MinimalTabBar`](tabs.md) for one view at a time.

## How it is made

`MinimalResizable(…)`

- `required Widget first`: The first pane (the start side, or the top).
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Side by side (Axis.horizontal) or stacked.
- `double? fraction`: The first pane's share, when the app holds it.
- `double initialFraction = 0.5`: Where a split that holds its own share starts.
- `ValueChanged<double>? onChanged`: A drag's, a key's or a screen reader's new share.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `bool handle = false`: Whether a grip shows on the divider's middle.
- `String? semanticLabel`: Supplies the component’s accessible label.
- `FocusNode? focusNode`: The divider's keyboard stop (the arrows move it).
- `bool autofocus = false`: Whether the divider takes focus when it first shows.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: MinimalResizable(
        minFirst: 88,
        minSecond: 88,
        handle: true,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
