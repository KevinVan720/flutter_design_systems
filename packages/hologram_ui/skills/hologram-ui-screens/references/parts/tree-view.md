# Tree view: `HologramTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`HologramBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`HologramAccordion`](accordion.md) for a single level.
- [`HologramNavigationRail`](navigation-drawer.md) for the main places of an app.

## How it is made

`HologramTreeView<T>(…)`

- `required HologramTreeController<T> controller`: The nodes, the open branches and the choice: a `HologramTreeController`.
- `required String Function(T) labelOf`: A node's words.
- `Widget? Function(BuildContext, T)? leading`: A glyph before a node's words; null for none.
- `ValueChanged<T>? onActivate`: Called when a node is chosen (Enter, or a press).
- `String Function(int, int, int)? levelHint`: What a screen reader hears of a row's level and place.
- `String? semanticLabel`: What a screen reader calls it.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class BrowseFolders extends StatefulWidget {
  const BrowseFolders({super.key});

  @override
  State<BrowseFolders> createState() => _BrowseFoldersState();
}

class _BrowseFoldersState extends State<BrowseFolders> {
  final folders = HologramTreeController<String>(
    roots: const ['Files'],
    childrenOf: (folder) => switch (folder) {
      'Files' => const ['Notes', 'Maps'],
      'Notes' => const ['Ideas', 'Drafts'],
      _ => const [],
    },
    // Open at its first level, so the tree reads as one.
    expanded: const ['Files'],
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
      child: HologramTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
