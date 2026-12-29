# Empty state: `BrutalStateView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`BrutalSkeleton`](skeleton.md) while the content is loading.

## How it is made

`BrutalStateView(…)`

- `required BrutalState state`: Which state it reports.
- `required Widget title`: A short heading for the empty state.
- `Widget? message`: Why, and what to do next.
- `Widget? icon`: An icon in place of the state's own (not shown while loading).
- `List<Widget> actions = const []`: Supplies the actions in reading order.

## Its pieces

`BrutalState`: `empty`, `error`, `loading`, `success`

Used with it: [`BrutalButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
                BrutalButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : BrutalStateView(
              state: BrutalState.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                BrutalButton(
                  child: Text('Add book'),
                  onPressed: () => setState(() => added = true),
                ),
              ],
            ),
    ),
  );
}
```
