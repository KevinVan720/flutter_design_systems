# Empty state: `BacklitStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`BacklitSkeleton`](skeleton.md) while the content is loading.

## How it is made

`BacklitStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do about it.
- `BacklitIconData? icon`: An icon in the round mark; null: the tone's own.
- `BacklitTone tone = BacklitTone.neutral`: What it says has happened.
- `List<Widget> actions = const []`: Buttons under the message.
- `bool compact = false`: A smaller mark and heading, for a panel.

## Its pieces

`BacklitIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether what the lines enclose is filled.

`BacklitTone`: `neutral`, `success`, `warning`, `danger`

Used with it: [`BacklitButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
                BacklitButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : BacklitStatusView(
              icon: BacklitIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                BacklitButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
