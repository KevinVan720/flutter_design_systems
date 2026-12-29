# Tree view: `PixelTree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`PixelBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`PixelAccordion`](accordion.md) for a single level.
- [`PixelNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`PixelTree<T>(…)`

- `required PixelTreeController<T> controller`: The rows and which are open and chosen.
- `required String Function(T) labelOf`: A row's label.
- `Widget? Function(T, {required bool expanded})? iconOf`: A row's glyph.
- `ValueChanged<T>? onActivate`: Opens a row.
- `String? semanticLabel`: Its name, for a screen reader.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = PixelTreeController<String>(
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
      child: PixelTree<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
