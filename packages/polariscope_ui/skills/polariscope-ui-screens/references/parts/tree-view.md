# Tree view: `PolariscopeTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`PolariscopeBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`PolariscopeAccordion`](accordion.md) for a single level.
- [`PolariscopeNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`PolariscopeTree<T>(…)`

- `required PolariscopeTreeController<T> controller`: The nodes.
- `required String Function(T) labelOf`: A node's words.
- `Widget? Function(T, {required bool expanded})? iconOf`: A node's glyph; none when null.
- `ValueChanged<T>? onActivate`: Called when a node is opened (Enter, or a tap on a leaf).
- `String? semanticLabel`: What a screen reader calls the tree.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = PolariscopeTreeController<String>(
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
      child: PolariscopeTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
