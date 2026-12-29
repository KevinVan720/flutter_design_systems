# Tree view: `AntTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`AntBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`AntCollapse`](accordion.md) for a single level.
- [`AntSider`](navigation-drawer.md) for the main places of an app.

## How it is made

`AntTree<T>(…)`

- `required AntTreeController<T> controller`: The nodes.
- `required String Function(T) labelOf`: A node's words.
- `Widget? Function(T, {required bool expanded})? iconOf`: A node's icon.
- `bool showLine = false`: Whether lines join the nodes.
- `Set<T>? checked`: The nodes without others in them that are ticked: each row has a check box then, and one that holds others is ticked when all in it are.
- `ValueChanged<Set<T>>? onCheckedChanged`: Called with the nodes that are to be ticked.
- `ValueChanged<T>? onActivate`: Called with a node that is opened: a double press, or Enter.
- `String? semanticLabel`: What a screen reader calls it.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = AntTreeController<String>(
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
      child: AntTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
