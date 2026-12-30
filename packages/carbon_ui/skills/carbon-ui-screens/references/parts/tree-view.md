# Tree view: `CarbonTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`CarbonBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`CarbonAccordion`](accordion.md) for a single level.
- [`CarbonSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`CarbonTree<T>(…)`

- `required CarbonTreeController<T> controller`: Its nodes.
- `required String Function(T) labelOf`: A node's label.
- `Widget? Function(T)? iconOf`: A node's icon; null: none (an `Icon` is redrawn with square caps).
- `ValueChanged<T>? onActivate`: Called when a node is opened.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`CarbonTreeController<T>(…)`

- `required List<T> roots`
- `required List<T> Function(T) childrenOf`: The children of a node; empty when it has none.
- `Iterable<T> expanded = const []`

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});
  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = CarbonTreeController<String>(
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
      child: CarbonTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
