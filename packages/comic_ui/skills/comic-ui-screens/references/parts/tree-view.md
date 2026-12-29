# Tree view: `ComicTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`ComicBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`ComicAccordion`](accordion.md) for a single level.
- [`ComicNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`ComicTreeView<T>(…)`

- `Widget Function(BuildContext, T)? labelBuilder`: Draws a row's words as a widget in place of `labelOf`'s string, which stays what a screen reader and type-ahead read.
- `required RawTreeController<T> controller`: The nodes, what is open and what is picked.
- `required String Function(T) labelOf`: A node's label.
- `ValueChanged<T>? onActivate`: Told when a leaf is pressed, or a row gets Enter.
- `String? semanticLabel`: What a screen reader calls the tree.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      child: ComicTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
