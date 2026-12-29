# Breadcrumbs: `CivicBreadcrumbs`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`CivicTree`](tree-view.md) to show the other folders too.
- [`CivicStepIndicator`](step-progress.md) for the steps of a task.

## How it is made

`CivicBreadcrumbs(…)`

- `required List<CivicBreadcrumb> items`: Path from the outermost folder to the current location.

## Its pieces

`CivicBreadcrumb(…)`

- `required String label`: Its name.
- `Widget? labelWidget`: What stands in place of `label`'s words (a label with a count, words in two styles); null shows `label`, which stays its name to a screen reader.
- `VoidCallback? onPressed`: Goes there; null for the page the reader is on, said in plain words.
- `Uri? url`: The place's address, a route or a web address: with one, the crumb is read as a link to it (`CivicLink.url`); without one, as a button.

Used with it: [`CivicButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicBreadcrumbs(
          items: [
            CivicBreadcrumb(
              label: 'Files',
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CivicBreadcrumb(label: 'Drafts'),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CivicButton(
            expand: false,
            onPressed: () => setState(() => inDrafts = true),
            child: Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
