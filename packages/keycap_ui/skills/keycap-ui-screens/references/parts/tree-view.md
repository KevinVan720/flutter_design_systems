# Tree view: `KeycapTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`KeycapBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`KeycapAccordion`](accordion.md) for a single level.
- [`KeycapSideNavigation`](navigation-drawer.md) for the main places of an app.

## How it is made

`KeycapTree<T>(…)`

- `required RawTreeController<T> controller`: The rows and which are open and chosen.
- `required String Function(T) labelOf`: A row's label.
- `ValueChanged<T>? onActivate`: Opens a row.
- `String? semanticLabel`: Its name, for a screen reader.
- `Widget Function(T, bool)? iconOf`: A row's icon.
- `Widget Function(BuildContext, T)? itemBuilder`: A row's text as a widget, in place of `labelOf`'s (which a screen reader and the type-ahead still read), set in the row's text style.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      child: KeycapTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
