# Empty state: `Fluent2EmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`Fluent2StatusView`](status-view.md) when something went wrong.
- [`Fluent2Skeleton`](skeleton.md) while the content is loading.

## How it is made

`Fluent2EmptyState(…)`

- `required Widget title`: What is empty, in a line.
- `Widget? body`: Supplies the explanation beneath the heading.
- `Widget icon = const Fluent2Icon(Fluent2Icons.documentText)`: The icon over title.
- `Widget? actionLabel`: Sets the text of the empty state’s action.
- `Widget? actionIcon`: Places an icon alongside the empty state’s action.
- `VoidCallback? onAction`: Runs the empty state’s action.
- `Key? actionKey`: The action button's key, for tests and tours.

Used with it: [`Fluent2Button`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
                Fluent2Button(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : Fluent2EmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onAction: () => setState(() => added = true),
            ),
    ),
  );
}
```
