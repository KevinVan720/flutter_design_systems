# Link: `SketchLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`SketchButton`](button.md) for something that happens on this screen.

## How it is made

`SketchLink(label, …)`

- `Widget label`: The text, usually a `Text`.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`SketchPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => SketchLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      SketchPageRoute<void>(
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
                SketchLink(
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
