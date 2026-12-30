# Link: `HologramLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`HologramButton`](button.md) for something that happens on this screen.

## How it is made

`HologramLink(child, …)`

- `Widget child`: The words.
- `required VoidCallback? onPressed`: Called on a tap or Enter; null turns the link off.
- `String? semanticLabel`: What a screen reader says in place of the words.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`HologramPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => HologramLink(
    const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      HologramPageRoute<void>(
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
                HologramLink(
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
