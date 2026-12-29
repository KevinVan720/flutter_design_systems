# Breadcrumbs: `NeumorphicBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`NeumorphicTreeView`](tree-view.md) to show the other folders too.
- [`NeumorphicStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`NeumorphicBreadcrumb(…)`

- `required List<NeumorphicCrumb> crumbs`: Path from the outermost folder to the current location.

## Its pieces

`NeumorphicCrumb(…)`

- `required Widget label`: The place's name.
- `VoidCallback? onPressed`: Goes to the place; the last crumb, the current place, takes none.

Used with it: [`NeumorphicButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
        NeumorphicBreadcrumb(
          crumbs: [
            NeumorphicCrumb(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const NeumorphicCrumb(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          NeumorphicButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
