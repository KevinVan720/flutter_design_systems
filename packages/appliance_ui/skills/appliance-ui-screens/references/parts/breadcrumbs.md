# Breadcrumbs: `ApplianceBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`ApplianceTree`](tree-view.md) to show the other folders too.
- [`ApplianceStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`ApplianceBreadcrumb(…)`

- `required List<ApplianceCrumb> crumbs`: Path from the outermost folder to the current location.
- `String? semanticLabel`: The trail's name for a screen reader; null says `ApplianceLocalizations.breadcrumbLabel` ("Breadcrumb").

## Its pieces

`ApplianceCrumb(label, …)`

- `Widget label`: Its text: a `Text` in the trail's print (said to a screen reader), or any widget as given.
- `VoidCallback? onPressed`: Goes back to it; null for the page you are on.

Used with it: [`ApplianceButton`](button.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
        ApplianceBreadcrumb(
          crumbs: [
            ApplianceCrumb(
              Text('Files'),
              onPressed: inDrafts
                  ? () => setState(() => inDrafts = false)
                  : null,
            ),
            if (inDrafts) const ApplianceCrumb(Text('Drafts')),
          ],
        ),
        const SizedBox(height: 12),
        if (inDrafts)
          const Text('Drafts folder')
        else
          ApplianceButton(
            child: Text('Open Drafts'),
            onPressed: () => setState(() => inDrafts = true),
          ),
      ],
    ),
  );
}
```
