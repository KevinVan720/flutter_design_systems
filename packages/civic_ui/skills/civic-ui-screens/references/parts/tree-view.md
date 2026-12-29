# Tree view: `CivicTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`CivicBreadcrumbs`](breadcrumbs.md) for the way back from one page.
- [`CivicAccordion`](accordion.md) for a single level.
- [`CivicSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`CivicTree<T>(…)`

- `required RawTreeController<T> controller`: Holds the branches, which are open and which is chosen.
- `required String Function(T) labelOf`: Says each branch.
- `Widget? Function(T)? iconOf`: An icon before each branch’s label.
- `ValueChanged<T>? onActivate`: Receives the branch opened with Enter or a press.
- `String? semanticLabel`: Names the tree for a screen reader.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:civic_ui/civic_ui.dart';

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
  Widget build(BuildContext context) => CivicTree<String>(
    controller: folders,
    semanticLabel: 'Folders',
    labelOf: (folder) => folder,
  );
}
```
