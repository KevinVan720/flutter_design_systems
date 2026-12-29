# Empty state: `PixelStatusView`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`PixelSkeleton`](skeleton.md) while the content is loading.

## How it is made

`PixelStatusView(…)`

- `required Widget title`: What will be here.
- `Widget? message`: How it gets here.
- `PixelIconData? icon`: The glyph over the title.
- `PixelTone? tone`: Colours the glyph (a failure in danger, a success in success); null keeps it quiet.
- `List<Widget> actions = const []`: The thing to do: a key.
- `bool compact = false`: Whether it sits in a small place (a card, a list): a smaller glyph and title.

## Its pieces

`PixelTone`: `info`, `success`, `warning`, `danger`

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelIconData`](drawn-in-pixels.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
                const PixelGapY(6),
                PixelButton(
                  onPressed: () => setState(() => added = false),
                  child: const Text('Remove book'),
                ),
              ],
            )
          : PixelStatusView(
              icon: PixelIcons.folder,
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                PixelButton(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
```
