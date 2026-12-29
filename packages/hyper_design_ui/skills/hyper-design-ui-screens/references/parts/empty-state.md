# Empty state: `HyperStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`HyperSkeleton`](skeleton.md) while the content is loading.

## How it is made

`HyperStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do next.
- `HyperIconData? icon`: The icon above the title. By default it follows the tone.
- `HyperTone tone = HyperTone.neutral`: What it says has happened.
- `List<Widget> actions = const []`: Buttons under the message.
- `bool compact = false`: Whether to use a smaller icon and title, for a small panel.

## Its pieces

`HyperIconData(path, …)`

- `String path`: The SVG path data.
- `Size box = const Size(24, 24)`: The box the path lies in.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether it is a shape and not lines.

`HyperTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`HyperButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
                HyperButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HyperStatusView(
              icon: HyperIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HyperButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
