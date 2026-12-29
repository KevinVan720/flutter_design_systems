# Empty state: `CyberdeckEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`CyberdeckStatusView`](status-view.md) when something went wrong.
- [`CyberdeckSkeleton`](skeleton.md) while the content is loading.

## How it is made

`CyberdeckEmptyState(…)`

- `required Widget title`: Short heading.
- `Widget? message`: Supporting explanation.
- `Widget? icon`: Schematic icon above the title.
- `Widget? action`: Optional call-to-action button.

Used with it: [`CyberdeckButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                CyberdeckButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : CyberdeckEmptyState(
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              action: CyberdeckButton(
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}
```
