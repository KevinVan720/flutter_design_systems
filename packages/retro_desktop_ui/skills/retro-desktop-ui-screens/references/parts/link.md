# Link: `RetroDesktopLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`RetroDesktopButton`](button.md) for something that happens on this screen.

## How it is made

`RetroDesktopLink(label, …)`

- `Widget label`: Destination name shown to the reader.
- `VoidCallback? onPressed`: Opens the guide or returns to the library.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `bool inSentence = false`: Whether the link follows surrounding text instead of standing alone.
- `bool busy = false`: Whether the action is in progress and further activation is blocked.

Used with it: [`RetroDesktopPageRoute`](page.md), [`RetroDesktopSurface`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopLink(
      Text('Reading guide'),
      onPressed: () => Navigator.of(context).push<void>(
        RetroDesktopPageRoute<void>(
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
                  RetroDesktopLink(
                    Text('Back to library'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
```
