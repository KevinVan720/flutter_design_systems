# Empty state: `MinimalEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`MinimalStatusView`](status-view.md) when something went wrong.
- [`MinimalSkeleton`](skeleton.md) while the content is loading.

## How it is made

`MinimalEmptyState(…)`

- `required Widget icon`: Its icon.
- `required Widget title`: What is empty.
- `Widget? body`: What fills it.
- `Widget? actionLabel`: What its button says.
- `VoidCallback? onAction`: Runs the empty state’s action.

Used with it: [`MinimalButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
                MinimalButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : MinimalEmptyState(
              icon: Icon(LucideIcons.inbox),
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
