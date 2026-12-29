# Tree view: `CyberdeckTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`CyberdeckBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`CyberdeckAccordion`](accordion.md) for a single level.
- [`CyberdeckScaffold`](navigation-drawer.md) for the main places of an app.

## How it is made

`CyberdeckTreeView<T>(…)`

- `required RawTreeController<T> controller`: Tree hierarchy, expansion, and selection controller.
- `required String Function(T) labelOf`: Formats a node's display label.
- `Widget Function(BuildContext, T, Set<WidgetState>)? itemBuilder`: Builds a row's content after its chevron; `labelOf`'s words in the body style when null.
- `ValueChanged<T>? onActivate`: Called when a node is activated.
- `String? semanticLabel`: Screen-reader label.

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      child: CyberdeckTreeView<String>(
        semanticLabel: 'Folders',
        controller: folders,
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
