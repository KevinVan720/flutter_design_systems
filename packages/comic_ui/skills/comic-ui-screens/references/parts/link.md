# Link: `ComicLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`ComicButton`](button.md) for something that happens on this screen.

## How it is made

`ComicLink(label, …)`

- `Widget label`: Destination name shown to the reader.
- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `FocusNode? focusNode`: Caller-owned focus and sentence underline.
- `bool inSentence = true`: Underlines the link when it appears within prose.
- `bool autofocus = false`: Whether the part asks for the focus when it first appears.

Used with it: [`ComicPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => ComicLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      ComicPageRoute<void>(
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
                ComicLink(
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
