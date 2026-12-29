# Link: `NeumorphicLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`NeumorphicButton`](button.md) for something that happens on this screen.

## How it is made

`NeumorphicLink(…)`

- `required Widget child`: The widget shown on the control.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `FocusNode? focusNode`: The link's keyboard focus.
- `AlignmentGeometry alignment = AlignmentDirectional.centerStart`: Placement of a hugging surface inside a wider slot.
- `bool busy = false`: Whether an operation is in progress and activation is blocked.
- `bool showBusy = true`: Whether the busy state displays its progress indicator.
- `Widget? leading`: Optional content before the main text.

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
