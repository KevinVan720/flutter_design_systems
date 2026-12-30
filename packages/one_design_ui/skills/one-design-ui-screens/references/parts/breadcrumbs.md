# Breadcrumbs: `OneBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`OneTree`](tree-view.md) to show the other folders too.
- [`OneStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`OneBreadcrumb(…)`

- `required List<OneCrumb> crumbs`: The path from the top level to the current page. Each `OneCrumb` has a label; a parent also has `onPressed`.
- `String? semanticLabel`: The name of the path, for a screen reader.

## Its pieces

`OneCrumb(…)`

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`OneButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneBreadcrumb(
          crumbs: [
            OneCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const OneCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          OneButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
