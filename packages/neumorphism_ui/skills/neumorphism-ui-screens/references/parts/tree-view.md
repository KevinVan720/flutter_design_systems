# Tree view: `NeumorphicTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`NeumorphicBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`NeumorphicAccordion`](accordion.md) for a single level.
- [`NeumorphicNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`NeumorphicTreeView<T>(…)`

- `required RawTreeController<T> controller`: The roots, the children, and which are open and chosen.
- `required String Function(T) labelOf`: A row's label.
- `Widget Function(BuildContext, T)? labelBuilder`: A row's text drawn in place of `labelOf`'s (a `Text` takes the row's lettering); `labelOf` still names the row for a screen reader and type-to-find.
- `ValueChanged<T>? onActivate`: Called by Enter or a press on a row.
- `Widget? Function(T)? iconOf`: A row's icon.
- `String? semanticLabel`: What a screen reader calls the tree.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      child: NeumorphicTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
