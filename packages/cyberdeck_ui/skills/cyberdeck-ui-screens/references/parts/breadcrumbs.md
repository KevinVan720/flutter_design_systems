# Breadcrumbs: `CyberdeckBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`CyberdeckTreeView`](tree-view.md) to show the other folders too.
- [`CyberdeckStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`CyberdeckBreadcrumb(…)`

- `required List<CyberdeckBreadcrumbItem> items`: Ordered trail from root to current location.
- `Widget? separator`: Between the items, in place of the chevron; coloured and sized by an `IconTheme`.

## Its pieces

`CyberdeckBreadcrumbItem(…)`

- `required Widget label`: Segment label: a `Text` is set in condensed capitals; any other widget is laid out as given.
- `String? semanticLabel`: What a screen reader calls it: `label`'s words when null.
- `VoidCallback? onPressed`: Callback for navigating back to this ancestor; null for the current page.

Used with it: [`CyberdeckButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckBreadcrumb(
          items: [
            CyberdeckBreadcrumbItem(
              label: Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const CyberdeckBreadcrumbItem(label: Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          CyberdeckButton(
            onPressed: () => setState(() => inDrafts = true),
            child: const Text('Open Drafts'),
          ),
      ],
    ),
  );
}
```
