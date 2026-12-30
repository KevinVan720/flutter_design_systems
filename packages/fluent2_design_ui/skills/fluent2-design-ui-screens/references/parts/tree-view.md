# Tree view: `Fluent2Tree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`Fluent2Breadcrumb`](breadcrumbs.md) for the way back from one page.
- [`Fluent2Accordion`](accordion.md) for a single level.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`Fluent2Tree<T>(…)`

- `required List<Fluent2TreeItem<T>> items`: The top-level items, in order.
- `T? value`: The selected leaf's value.
- `ValueChanged<T>? onChanged`: Receives the updated value.
- `Set<T>? initiallyExpanded`: The branches open on the first frame.
- `Fluent2TreeSize size = Fluent2TreeSize.medium`: Selects the size of the component.
- `String? semanticLabel`: What a screen reader calls the tree.

## Its pieces

`Fluent2TreeItem<T>(value, label, …)`

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `Widget? openIcon`: The icon while the item is open; `icon` when null.
- `String? aside`: A small text at the end, such as a count.
- `List<Fluent2TreeItem<T>> children = const []`: The items inside it.

`Fluent2TreeSize`: `small`, `medium`

## Browse folders

Expand Files to reveal Notes and Maps. Move to Maps, then return to Files and close the branch.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Tree<String>(
        semanticLabel: 'Folders',
        items: [
          Fluent2TreeItem(
            'files',
            'Files',
            children: [
              Fluent2TreeItem('notes', 'Notes'),
              Fluent2TreeItem('maps', 'Maps'),
            ],
          ),
        ],
      ),
    ),
  );
}
```
