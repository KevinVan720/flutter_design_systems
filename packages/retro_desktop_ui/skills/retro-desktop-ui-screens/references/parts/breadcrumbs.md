# Breadcrumbs: `RetroDesktopBreadcrumb`

Breadcrumbs show where a page lies and lead back to the levels above it.

**Use them** for a page several levels deep, such as a folder within folders.

**Use instead:**

- [`RetroDesktopTreeView`](tree-view.md) to show the other folders too.
- [`RetroDesktopStepProgress`](step-progress.md) for the steps of a task.

## How it is made

`RetroDesktopBreadcrumb(…)`

- `required List<RetroDesktopBreadcrumbItem> items`: Path from the outermost folder to the current location.
- `String? semanticLabel`: The trail's accessible name; defaults to the localized "Breadcrumbs".

## Its pieces

`RetroDesktopBreadcrumbItem(label, …)`

- `String label`: The place's name.
- `VoidCallback? onPressed`: Goes to this place; null leaves it as text.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Go up to a parent folder

From Drafts, choose Files to return to its parent folder. Open Drafts again to restore the trail.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopBreadcrumb(
            items: [
              RetroDesktopBreadcrumbItem(
                'Files',
                onPressed: inDrafts
                    ? () => setState(() => inDrafts = false)
                    : null,
              ),
              if (inDrafts) const RetroDesktopBreadcrumbItem('Drafts'),
            ],
          ),
          const SizedBox(height: 12),
          if (inDrafts)
            const Text('Drafts folder')
          else
            RetroDesktopButton(
              Text('Open Drafts'),
              onPressed: () => setState(() => inDrafts = true),
            ),
        ],
      ),
    ),
  );
}
```
