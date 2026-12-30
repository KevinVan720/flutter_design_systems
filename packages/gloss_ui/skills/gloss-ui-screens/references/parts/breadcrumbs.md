# Breadcrumbs: `GlossBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`GlossTree`](tree-view.md) to show the other folders too.
- [`GlossStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`GlossBreadcrumb(…)`

- `required List<GlossCrumb> crumbs`: Path from the outermost folder to the current location.

## Its pieces

`GlossCrumb(label, …)`

- `Widget label`: Its text.
- `VoidCallback? onPressed`: Goes there; null for the last step, the current page.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.

Used with it: [`GlossButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
        GlossBreadcrumb(
          crumbs: [
            GlossCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const GlossCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          GlossButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
