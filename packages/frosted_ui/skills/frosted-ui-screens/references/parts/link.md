# Link: `FrostedLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`FrostedButton`](button.md) for something that happens on this screen.

## How it is made

`FrostedLink(text, …)`

- `String text`: The whole text.
- `required String link`: The part of `text` that is the link.
- `required VoidCallback? onPressed`: Called when the link is pressed; null disables it.
- `Key? linkKey`: The key of the link.
- `TextAlign textAlign = TextAlign.start`: How the lines are aligned.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Used with it: [`FrostedPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => FrostedLink(
    'Reading guide',
    link: 'Reading guide',
    onPressed: () => Navigator.of(context).push<void>(
      FrostedPageRoute<void>(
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
                FrostedLink(
                  'Back to library',
                  link: 'Back to library',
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
