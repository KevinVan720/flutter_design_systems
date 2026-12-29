# Tree view: `HyperTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`HyperBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`HyperAccordion`](accordion.md) for a single level.
- [`HyperNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`HyperTree<T>(…)`

- `required HyperTreeController<T> controller`: Holds the items and which of them are open.
- `required String Function(T) labelOf`: The text of an item.
- `Widget? Function(T, {required bool expanded})? iconOf`: The icon of an item. Null shows none.
- `ValueChanged<T>? onActivate`: Called when an item is opened with Enter, or when an item without children is tapped.
- `String? semanticLabel`: The name of the tree, for a screen reader.

Used with it: [`HyperCard`](card.md).

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = HyperTreeController<String>(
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
      child: HyperCard(
        style: const HyperStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
        ),
        child: HyperTree<String>(
          semanticLabel: 'Folders',
          controller: folders,
          labelOf: (folder) => folder,
        ),
      ),
    ),
  );
}
```
