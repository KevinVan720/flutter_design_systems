# Resizable panels: `ApplianceSplitView`

Resizable panels are two panes with an edge between them that people can move.

**Use them** on a wide window, for two views used together, such as a list and a message.

**Use instead:**

- [`showApplianceSideSheet`](side-sheet.md) for details that come and go.
- [`ApplianceTabBar`](tabs.md) for one view at a time.

## How it is made

`ApplianceSplitView(…)`

- `required Widget first`: The first pane.
- `required Widget second`: The second pane.
- `Axis axis = Axis.horizontal`: Side by side (Axis.horizontal) or stacked.
- `double? fraction`: The first pane's share, when you hold it.
- `double initialFraction = 0.4`: The first pane's share to start with.
- `ValueChanged<double>? onChanged`: Called with the first pane's new share.
- `double minFirst = 160`: The minimum extent of the first pane.
- `double minSecond = 160`: The minimum extent of the second pane.
- `String? semanticLabel`: The grip's name for a screen reader.

## Resize the panes

Drag the divider between Files and Notes, or focus it and use the horizontal arrow keys. Watch the two panes exchange space.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ResizePanes extends StatelessWidget {
  const ResizePanes({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const SizedBox(
      height: 140,
      child: ApplianceSplitView(
        minFirst: 88,
        minSecond: 88,
        first: Center(child: Text('Files')),
        second: Center(child: Text('Notes')),
      ),
    ),
  );
}
```
