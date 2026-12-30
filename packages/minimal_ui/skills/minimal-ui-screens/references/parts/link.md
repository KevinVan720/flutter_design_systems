# Link: `MinimalLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`MinimalButton`](button.md) for something that happens on this screen.

## How it is made

`MinimalLink(label, …)`

- `Widget label`: The text.
- `VoidCallback? onPressed`: Called when pressed; null disables the link.
- `bool external = false`: Whether the link leaves the app, which adds a small arrow.
- `TextStyle? textStyle`: The text style to start from; `MinimalThemeData.body` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
