# Tree view: `WeTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`WeBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`WeAccordion`](accordion.md) for a single level.
- [`WeNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`WeTree<T>(…)`

- `required WeTreeController<T> controller`: The nodes.
- `required String Function(T) labelOf`: A node's words.
- `Widget? Function(T, {required bool expanded})? iconOf`: What stands before a node's words.
- `ValueChanged<T>? onActivate`: Called with a node that is opened: by Enter, or a press on one that has no others in it.
- `String? semanticLabel`: What a screen reader calls the tree.

Used with it: [`WeListGroup`](grouped-list.md).

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = WeTreeController<String>(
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
      child: WeListGroup(
        children: [
          WeTree<String>(
            semanticLabel: 'Folders',
            controller: folders,
            labelOf: (folder) => folder,
          ),
        ],
      ),
    ),
  );
}
```
