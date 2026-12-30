# Link: `PixelLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`PixelButton`](button.md) for something that happens on this screen.

## How it is made

`PixelLink(label, …)`

- `Widget label`: The text: usually a `Text`.
- `required VoidCallback? onPressed`: Follows the link; null turns it off.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader says, when the words are not enough.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`PixelGapY`](page.md), [`PixelPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => PixelLink(
    const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      PixelPageRoute<void>(
        builder: (context) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Borrow a book for up to three weeks.',
                  textAlign: TextAlign.center,
                ),
                const PixelGapY(6),
                PixelLink(
                  const Text('Back to library'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
```
