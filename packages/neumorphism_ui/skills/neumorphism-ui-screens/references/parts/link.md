# Link: `NeumorphicLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`NeumorphicButton`](button.md) for something that happens on this screen.

## How it is made

`NeumorphicLink(…)`

- `required Widget child`: The widget shown on the control.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AlignmentGeometry alignment = AlignmentDirectional.centerStart`: Where the link is in a wider space.
- `bool busy = false`: Whether the action is going on.
- `bool showBusy = true`: Whether a loading mark shows while it is `busy`.
- `Widget? leading`: A widget before the text, such as an icon.

Used with it: [`NeumorphicPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicLink(
    child: Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      NeumorphicPageRoute<void>(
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
                NeumorphicLink(
                  child: Text('Back to library'),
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
