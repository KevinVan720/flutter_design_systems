# Empty state: `AntEmpty`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`AntResult`](status-view.md) when something went wrong.
- [`AntSkeleton`](skeleton.md) while the content is loading.

## How it is made

`AntEmpty(…)`

- `Widget? description`: The line under the picture; the localized "No results" when null.
- `AntEmptyImage image = AntEmptyImage.standard`: Which picture stands there.
- `Widget? picture`: A picture of the app's own, in place of `image`.
- `Widget? child`: What to do about it, under the words: a button.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntEmptyImage`: `standard`, `simple`

Used with it: [`AntButton`](icon-button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
                AntButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : AntEmpty(
              description: const Text('Books you save will appear here.'),
              child: AntButton(
                type: AntButtonType.primary,
                onPressed: () => setState(() => added = true),
                child: const Text('Add book'),
              ),
            ),
    ),
  );
}
```
