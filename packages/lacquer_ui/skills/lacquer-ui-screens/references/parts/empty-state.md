# Empty state: `LacquerStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`LacquerSkeleton`](skeleton.md) while the content is loading.

## How it is made

`LacquerStatusView(…)`

- `required LacquerStatus status`: The state it shows.
- `required Widget title`: What it says first.
- `Widget? message`: More text under it.
- `Widget? icon`: Its icon; null: the state's own.
- `List<Widget> actions = const []`: Buttons under it.

## Its pieces

`LacquerStatus`: `empty`, `error`, `loading`, `success`

Used with it: [`LacquerButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
                LacquerButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : LacquerStatusView(
              status: LacquerStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                LacquerButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
