# Empty state: `NothingStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`NothingSkeleton`](skeleton.md) while the content is loading.

## How it is made

`NothingStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do next.
- `NothingIconData? icon`: The icon above the title. By default it follows the tone.
- `Widget? picture`: A picture in place of the icon, in a frame of dots.
- `NothingTone tone = NothingTone.neutral`: The kind of message: neutral, success, warning or danger. It sets the icon and its colour.
- `List<Widget> actions = const []`: Buttons under the message.
- `bool compact = false`: Whether to use a smaller icon and title, for a small panel.

## Its pieces

`NothingIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`NothingIconData.symbol(…)`: The path data of a Material Symbol, as its SVG file has it (a box 960 by 960 that ends at 0), filled.

`NothingTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`NothingButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
                NothingButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : NothingStatusView(
              icon: NothingIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                NothingButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
