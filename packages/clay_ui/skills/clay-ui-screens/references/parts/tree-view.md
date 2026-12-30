# Tree view: `ClayTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`ClayBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`ClayAccordion`](accordion.md) for a single level.
- [`ClaySidebar`](navigation-drawer.md) for the main places of an app.

## How it is made

`ClayTree<T>(…)`

- `required ClayTreeController<T> controller`: The nodes and their state.
- `required String Function(T) labelOf`: A node's label.
- `Widget Function(BuildContext, T)? itemBuilder`: A node's row content as a widget, over `labelOf`'s words: a name with a count, a tag after it.
- `Widget? Function(T)? iconOf`: A node's icon.
- `ValueChanged<T>? onActivate`: A node opened (Enter, or a tap on a leaf).
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`ClayTreeController<T>(…)`

- `required List<T> roots`
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:clay_ui/clay_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = ClayTreeController<String>(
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
      child: ClayTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
