# Breadcrumbs: `BrutalBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`BrutalTree`](tree-view.md) to show the other folders too.
- [`BrutalStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`BrutalBreadcrumb(…)`

- `required List<BrutalCrumb> crumbs`: Path from the outermost folder to the current location.
- `String? semanticLabel`: What a screen reader calls the path as a whole; null says `BrutalLocalizations.breadcrumbLabel` ("Breadcrumb").

## Its pieces

`BrutalCrumb(label, …)`

- `Widget label`: Its name.
- `VoidCallback? onPressed`: Goes there; null for the page you are on.

Used with it: [`BrutalButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        BrutalBreadcrumb(
          crumbs: [
            BrutalCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const BrutalCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          BrutalButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
