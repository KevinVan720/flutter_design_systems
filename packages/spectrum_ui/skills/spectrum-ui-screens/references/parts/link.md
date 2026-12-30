# Link: `SpectrumLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`SpectrumButton`](button.md) for something that happens on this screen.

## How it is made

`SpectrumLink(…)`

- `required VoidCallback? onPressed`: Called when the link is pressed. Null disables it.
- `bool secondary = false`: Whether it has the colour of the text around it instead of the accent colour.
- `bool quiet = false`: Whether it is underlined only while it is hovered or focused.
- `SpectrumStaticColor? staticColor`: White or black, for a link on a picture or a coloured background.
- `FocusNode? focusNode`: The focus node of the link.
- `bool autofocus = false`: Whether it takes the focus when it appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `required Widget child`: The text of the link, usually a `Text`.

## Its pieces

`SpectrumStaticColor`: `white`, `black`

Used with it: [`SpectrumPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => SpectrumLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      SpectrumPageRoute<void>(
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
                const SizedBox(height: 12),
                SpectrumLink(
                  child: const Text('Back to library'),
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
