# Link: `CivicLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`CivicButton`](button.md) for something that happens on this screen.

## How it is made

`CivicLink(…)`

- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `required Widget child`: Destination name shown to the reader.
- `Uri? url`: Where it goes: a web address (`https://…`), or a route as the app's router names it (`Uri.parse('/permits')`), url_launcher's `Link` beneath.
- `String? semanticLabel`: What a screen reader says for it; null says `child`'s words.
- `TextStyle? textStyle`: The text's style, over the body's; its colour, when it has one, is the link's text colour at rest.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `WidgetStatesController? statesController`

`CivicLink.quiet(…)`: A link in the text's own text colour rather than the action colour: a back link, a link in a footer.

Used with it: [`CivicPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => CivicLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      CivicPageRoute<void>(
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
                CivicLink(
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
