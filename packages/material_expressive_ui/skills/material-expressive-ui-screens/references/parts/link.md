# Link: `ExpressiveLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) for something that happens on this screen.

## How it is made

`ExpressiveLink(text, …)`

- `Widget text`: Destination name shown to the reader.
- `required VoidCallback? onPressed`: Opens the guide or returns to the library.
- `String? semanticLabel`: What a screen reader says instead of `text`.
- `FocusNode? focusNode`: The focus node of its press target; null lets the target keep its own.
- `bool autofocus = false`: Whether it takes focus when first built.

Used with it: [`ExpressivePageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      ExpressivePageRoute<void>(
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
                ExpressiveLink(
                  Text('Back to library'),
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
