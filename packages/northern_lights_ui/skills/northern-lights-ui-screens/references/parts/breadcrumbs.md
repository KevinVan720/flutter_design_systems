# Breadcrumbs: `AuroraBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`AuroraTree`](tree-view.md) to show the other folders too.
- [`AuroraStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`AuroraBreadcrumb(…)`

- `required List<AuroraCrumb> crumbs`: The path from the top level to the current page. Each `AuroraCrumb` has a label; a parent also has `onPressed`.
- `String? semanticLabel`: The name of the path, for a screen reader.

## Its pieces

`AuroraCrumb(…)`

- `required String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed; null for the current page.

Used with it: [`AuroraButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraBreadcrumb(
          crumbs: [
            AuroraCrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const AuroraCrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          AuroraButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
