# Breadcrumbs: `BacklitBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`BacklitTree`](tree-view.md) to show the other folders too.
- [`BacklitStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`BacklitBreadcrumb(…)`

- `required List<BacklitCrumb> crumbs`: The path, from the top to the current page: each a `BacklitCrumb` with a label and, for a parent, `onPressed`.
- `String? semanticLabel`: Names the trail for a screen reader.

## Its pieces

`BacklitCrumb(…)`

- `required String label`: Its words.
- `VoidCallback? onPressed`: Goes there; null for the page that is open.

Used with it: [`BacklitButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitBreadcrumb(
          crumbs: [
            BacklitCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const BacklitCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          BacklitButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
