# Tree view: `BrutalTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`BrutalBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`BrutalAccordion`](accordion.md) for a single level.
- [`BrutalSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`BrutalTree<T>(…)`

- `required BrutalTreeController<T> controller`: The nodes, and which are open and selected.
- `required String Function(T) labelOf`: A node's label.
- `Widget? Function(T)? iconOf`: Returns the icon for a tree node.
- `ValueChanged<T>? onActivate`: Called when a node is chosen.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`BrutalTreeController<T>(…)`

- `required List<T> roots`
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`
- `bool multiSelectionEnabled = false`: Whether several nodes can be selected.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = BrutalTreeController<String>(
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
      child: BrutalTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
