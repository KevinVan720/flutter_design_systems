# Empty state: `CarbonStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`CarbonSkeleton`](skeleton.md) while the content is loading.

## How it is made

`CarbonStatusView(…)`

- `required CarbonStatus status`: What it says.
- `required Widget title`: Its title (a `Text` takes the title style).
- `Widget? message`: More text under it.
- `Widget? icon`: Its icon; null: the status's own (an `Icon` is redrawn with square caps).
- `List<Widget> actions = const []`: Buttons under it.

## Its pieces

`CarbonStatus`: `empty`, `error`, `offline`, `success`, `loading`

Used with it: [`CarbonButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
                CarbonButton(
                  onPressed: () => setState(() => added = false),
                  child: Text('Remove book'),
                ),
              ],
            )
          : CarbonStatusView(
              status: CarbonStatus.empty,
              title: Text('No books yet'),
              message: Text('Books you save will appear here.'),
              actions: [
                CarbonButton(
                  onPressed: () => setState(() => added = true),
                  child: Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
