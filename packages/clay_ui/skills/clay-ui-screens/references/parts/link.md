# Link: `ClayLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`ClayButton`](button.md) for something that happens on this screen.

## How it is made

`ClayLink(label, …)`

- `Widget label`: The text, usually a `Text`.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.

Used with it: [`ClayPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => ClayLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      ClayPageRoute<void>(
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
                ClayLink(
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
