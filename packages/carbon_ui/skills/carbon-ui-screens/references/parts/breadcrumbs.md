# Breadcrumbs: `CarbonBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`CarbonTree`](tree-view.md) to show the other folders too.
- [`CarbonStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`CarbonBreadcrumb(…)`

- `required List<CarbonCrumb> crumbs`: The pages, outermost first.
- `bool trailingSlash = true`: Whether a slash follows the last place too (Carbon's, unless `noTrailingSlash`).

## Its pieces

`CarbonCrumb(…)`

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page, which can't be pressed.

Used with it: [`CarbonButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonBreadcrumb(
          crumbs: [
            CarbonCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CarbonCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CarbonButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
