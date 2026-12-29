# Tree view: `TermTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`TermBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`TermAccordion`](accordion.md) for a single level.
- [`TermSideBar`](navigation-drawer.md) for the main places of an app.

## How it is made

`TermTree<T>(…)`

- `required RawTreeController<T> controller`: Holds the tree, its expanded branches and its selection.
- `required String Function(T) labelOf`: Returns a readable name for an item.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: A node's row after its disclosure, in place of `labelOf`'s text: an icon and text, a count.
- `ValueChanged<T>? onActivate`: Runs when the reader opens a row or node.
- `String? semanticLabel`: Names the component for a screen reader.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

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
    child: SingleChildScrollView(
      child: TermTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
