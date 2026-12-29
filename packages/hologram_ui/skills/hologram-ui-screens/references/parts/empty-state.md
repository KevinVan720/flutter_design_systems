# Empty state: `HologramStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`HologramSkeleton`](skeleton.md) while the content is loading.

## How it is made

`HologramStatusView(…)`

- `required Widget title`: What happened, in a few words.
- `Widget? message`: What to do about it.
- `Widget? icon`: Its glyph.
- `HologramTone? tone`: Colours the ring and glyph: a failure in danger, a success in success.
- `List<Widget> actions = const []`: Buttons under the words.
- `bool compact = false`: Whether it sits in a small place: a card or a list.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                HologramButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : HologramStatusView(
              icon: const Icon(LucideIcons.bookOpen),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                HologramButton.primary(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
