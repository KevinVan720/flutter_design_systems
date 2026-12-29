# Link: `BrutalLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`BrutalButton`](button.md) for something that happens on this screen.

## How it is made

`BrutalLink(label, …)`

- `Widget label`: Destination name shown to the reader.
- `required VoidCallback? onPressed`: Opens the guide or returns to the library.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`BrutalPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => BrutalLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      BrutalPageRoute<void>(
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
                BrutalLink(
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
