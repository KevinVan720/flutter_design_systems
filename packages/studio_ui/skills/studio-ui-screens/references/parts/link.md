# Link: `StudioLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`StudioButton`](button.md) for something that happens on this screen.

## How it is made

`StudioLink(label, …)`

- `Widget label`: Destination name shown to the reader.
- `required VoidCallback? onPressed`: Opens the guide or returns to the library.

Used with it: [`StudioPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:studio_ui/studio_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => StudioLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      StudioPageRoute<void>(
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
                StudioLink(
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
