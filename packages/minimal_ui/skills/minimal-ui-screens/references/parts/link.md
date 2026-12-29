# Link: `MinimalLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`MinimalButton`](button.md) for something that happens on this screen.

## How it is made

`MinimalLink(label, …)`

- `Widget label`: Destination name shown to the reader.
- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `bool external = false`: The link leaves the app (a web page, the mail app): an arrow out ends it.
- `TextStyle? textStyle`: The text style before the link's colour and underline; null takes the theme's body.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`MinimalPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => MinimalLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      MinimalPageRoute<void>(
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
                MinimalLink(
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
