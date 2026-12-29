# Tree view: `MinimalTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`MinimalBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`MinimalAccordion`](accordion.md) for a single level.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`MinimalTreeView<T>(…)`

- `required List<T> roots`: The top nodes.
- `required List<T> Function(T) childrenOf`: Returns a node’s children. An empty list marks a leaf.
- `required String Function(T) labelOf`: A node's label.
- `Widget? Function(BuildContext, T, bool)? iconBuilder`: Builds the icon shown beside a tree node.
- `List<T> initiallyExpanded = const []`: The nodes open at first.
- `T? selected`: The node selected, for an app that keeps the choice itself (the page open beside the tree).
- `ValueChanged<T>? onSelected`: Called with the node selected (a press, or Space).
- `ValueChanged<T>? onActivate`: A node's Enter, or a press on a leaf.
- `String? semanticLabel`: What a screen reader calls the tree.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalTreeView<String>(
        semanticLabel: 'Folders',
        roots: const ['Files'],
        childrenOf: (folder) =>
            folder == 'Files' ? const ['Notes', 'Maps'] : const [],
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
