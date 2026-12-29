# Breadcrumbs: `ExpressiveBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ExpressiveStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ExpressiveBreadcrumb(…)`

- `required List<ExpressiveBreadcrumbItem> items`: Path from the outermost folder to the current location.
- `int maxShown = 4`: How many steps show before the middle folds into a menu (at least 3: the root, the fold and the current page).
- `String? semanticLabel`: What a screen reader calls the trail; `Breadcrumbs` when null.

## Its pieces

`ExpressiveBreadcrumbItem(label, …)`

- `Widget label`: The step's name: `Orders`.
- `VoidCallback? onPressed`: Goes to the step's page.
- `Widget? icon`: A glyph before the label (a home glyph on the root), or none.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
        ExpressiveBreadcrumb(
          items: [
            ExpressiveBreadcrumbItem(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ExpressiveBreadcrumbItem(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ExpressiveOutlinedButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
