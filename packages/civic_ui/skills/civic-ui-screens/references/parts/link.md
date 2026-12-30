# Link: `CivicLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`CivicButton`](button.md) for something that happens on this screen.

## How it is made

`CivicLink(…)`

- `VoidCallback? onPressed`: Called when pressed.
- `required Widget child`: The text.
- `Uri? url`: Where it goes: a web address, or a route of the app such as `Uri.parse('/permits')`.
- `String? semanticLabel`: The name for a screen reader; `child` when null.
- `TextStyle? textStyle`: The text style, over the theme's.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows, such as `WidgetState.focused`; null creates a controller.

`CivicLink.quiet(…)`: A link in the text colour, such as in a footer.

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
