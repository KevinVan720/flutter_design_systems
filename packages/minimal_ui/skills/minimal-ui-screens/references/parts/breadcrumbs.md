# Breadcrumbs: `MinimalBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`MinimalTreeView`](tree-view.md) to show the other folders too.
- [`MinimalStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`MinimalBreadcrumb(…)`

- `required List<MinimalBreadcrumbItem> crumbs`: Path from the outermost folder to the current location.

## Its pieces

`MinimalBreadcrumbItem(label, …)`

- `String label`: What it says.
- `bool mono = false`: An identifier: printed in mono so ids read as data.
- `VoidCallback? onPressed`: Go to this step; null for a step that is only context.

Used with it: [`MinimalButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalBreadcrumb(
          crumbs: [
            MinimalBreadcrumbItem(
              'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const MinimalBreadcrumbItem('Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          MinimalButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
