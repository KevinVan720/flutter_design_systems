# Resizable panels: `RetroDesktopResizable`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showRetroDesktopSheet`](side-sheet.md) for details that come and go.
- [`RetroDesktopTabBar`](tabs.md) for one view at a time.

## How it is made

`RetroDesktopResizable(…)`

- `required Widget first`: The pane on the reading-start side.
- `required Widget second`: The panes, start then end (or top then bottom).
- `Axis axis = Axis.horizontal`: Which way they are laid out.
- `double initialFraction = .5`: Where the bar starts, 0 to 1.
- `double minFirst = 0`: The minimum extent of the first pane.
- `double minSecond = 0`: The minimum extent of the second pane.
- `ValueChanged<double>? onChanged`: Reports where the bar moved to.
- `String? semanticLabel`: The bar's name for a screen reader.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the bar takes the focus when it first appears and nothing else has it.

Used with it: [`RetroDesktopSurface`](page.md).

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const RetroDesktopSurface(
      child: SizedBox(
        height: 140,
        child: RetroDesktopResizable(
          minFirst: 88,
          minSecond: 88,
          first: Center(child: Text('Files')),
          second: Center(child: Text('Notes')),
        ),
      ),
    ),
  );
}
```
