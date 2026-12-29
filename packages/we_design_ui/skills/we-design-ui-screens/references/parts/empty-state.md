# Empty state: `WeStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`WeSkeleton`](skeleton.md) while the content is loading.

## How it is made

`WeStatusView(…)`

- `required Widget title`: What happened, in a few words. A screen reader hears it as a heading.
- `Widget? message`: More about it.
- `WeIconData? icon`: The icon over it; the `tone`'s own when null, none for a neutral one.
- `Widget? picture`: A picture in place of the icon.
- `WeTone tone = WeTone.neutral`: What it says has happened.
- `List<Widget> actions = const []`: What can be done, the main one first.
- `bool compact = false`: Whether it stands in a small place: a card, a list.

## Its pieces

`WeIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`WeIconData.lines(…)`: The SVG path data `path`, drawn as lines as thin as those of WeUI's outlined icons.

`WeTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`WeButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
                WeButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : WeStatusView(
              icon: WeIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                WeButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
