# Tree view: `StudioTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`StudioBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`StudioAccordion`](accordion.md) for a single level.
- [`StudioSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`StudioTree<T>(…)`

- `required StudioTreeController<T> controller`: The nodes, open and chosen.
- `required String Function(T) labelOf`: A node's label.
- `Widget? Function(T)? iconOf`: A node's icon.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: A node's row text in place of `labelOf`'s, given the row's states (hovered, focused, selected): a `Text` in the row's lettering, or any widget.
- `ValueChanged<T>? onActivate`: Opens a node.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`StudioTreeController<T>(…)`

- `required List<T> roots`
- `required List<T> Function(T) childrenOf`: A node's children (empty: a leaf).
- `Iterable<T> expanded = const []`
- `bool multiSelectionEnabled = false`: Whether more than one node can be selected.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:studio_ui/studio_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = StudioTreeController<String>(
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
      child: StudioTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
