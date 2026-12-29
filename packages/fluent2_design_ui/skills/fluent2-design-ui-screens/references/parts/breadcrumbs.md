# Breadcrumbs: `Fluent2Breadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`Fluent2Tree`](tree-view.md) to show the other folders too.
- [`Fluent2StepProgress`](step-progress.md) for the steps of a task.

## How it is made

`Fluent2Breadcrumb(…)`

- `required List<Fluent2BreadcrumbItem> items`: Path from the outermost folder to the current location.
- `Fluent2BreadcrumbSize size = Fluent2BreadcrumbSize.medium`: Fluent's `size`: the crumbs' height and type.
- `int? maxDisplayedItems`: At most this many places shown (the overflow button aside); null shows as many as the space holds.
- `String? semanticLabel`: What a screen reader calls the path; null is "Breadcrumb" in the app's language.

## Its pieces

`Fluent2BreadcrumbItem(label, …)`

- `String label`: The crumb's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `VoidCallback? onPressed`: Called when the crumb is pressed; null for the current page.
- `Widget? icon`: The glyph before `label`; null shows none.

`Fluent2BreadcrumbSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Button`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Breadcrumb(
          items: [
            Fluent2BreadcrumbItem(
              'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const Fluent2BreadcrumbItem('Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          Fluent2Button(
            onPressed: () => setState(() => inDrafts = true),
            child: Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
