# Tree view: `RetroDesktopTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`RetroDesktopBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`RetroDesktopAccordion`](accordion.md) for a single level.
- [`RetroDesktopNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`RetroDesktopTreeView<T>(…)`

- `required RawTreeController<T> controller`: Holds the tree’s nodes, expanded branches and selection.
- `required String Function(T) labelOf`: A node's label.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: A node's label as a widget, drawn in the row in `labelOf`'s place (a `Text` one line, in the row's text colour); `labelOf` stays what type-ahead and a screen reader read.
- `Widget? Function(T)? iconOf`: A node's icon, if any.
- `ValueChanged<T>? onActivate`: Called when a node is opened (Enter, or a double press).
- `String? semanticLabel`: The tree's name for a screen reader.

Used with it: [`RetroDesktopSurface`](page.md).

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = RawTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) =>
        folder == 'Files' ? const ['Notes', 'Maps'] : const [],
  );
  @override
  void dispose() {
    folders.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: RetroDesktopTreeView<String>(
          semanticLabel: 'Folders',
          controller: folders,
          labelOf: (folder) => folder,
        ),
      ),
    ),
  );
}
```
