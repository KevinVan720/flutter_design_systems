# Resizable panels: `ComicResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`ComicSheet`](side-sheet.md) for details that come and go.
- [`ComicTabBar`](tabs.md) for one view at a time.

## How it is made

`ComicResizable(…)`

- `required Widget first`: The pane before the rule.
- `required Widget second`: The pane after the rule.
- `Axis axis = Axis.horizontal`: Chooses the horizontal or vertical axis.
- `double? fraction`: first's share, when the caller holds it.
- `double initialFraction = .5`: first's share to begin with, when the widget holds it.
- `ValueChanged<double>? onChanged`: Told the new share as the rule moves.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `String? semanticLabel`: What a screen reader calls the rule.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:comic_ui/comic_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ComicResizable(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
