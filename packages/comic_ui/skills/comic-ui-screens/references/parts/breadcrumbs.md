# Breadcrumbs: `ComicBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ComicTreeView`](tree-view.md) to show the other folders too.
- [`ComicStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ComicBreadcrumb(items, …)`

- `List<ComicCrumb> items`: Path from the outermost folder to the current location.
- `String? semanticLabel`: Overrides the localized trail name.

## Its pieces

`ComicCrumb(label, …)`

- `String label`: The page's name.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `VoidCallback? onPressed`: Goes to that page.

Used with it: [`ComicButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:comic_ui/comic_ui.dart';

class VisitParent extends StatefulWidget {
  const VisitParent({super.key});
  @override
  State<VisitParent> createState() => _VisitParentState();
}

class _VisitParentState extends State<VisitParent> {
  bool inDrafts = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ComicBreadcrumb([
          ComicCrumb(
            'Files',
            onPressed: inDrafts ? () => setState(() => inDrafts = false) : null,
          ),
          if (inDrafts) const ComicCrumb('Drafts'),
        ]),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ComicButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
