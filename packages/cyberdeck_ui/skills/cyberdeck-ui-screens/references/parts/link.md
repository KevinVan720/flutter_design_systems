# Link: `CyberdeckLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`CyberdeckButton`](button.md) for something that happens on this screen.

## How it is made

`CyberdeckLink(…)`

- `required Widget label`: Visible link text.
- `required VoidCallback? onPressed`: Called when activated; null disables the link.
- `Widget? icon`: Optional trailing icon.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `FocusNode? focusNode`: Optional focus node.
- `bool autofocus = false`: Whether to take focus when mounted.

Used with it: [`CyberdeckPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckLink(
    label: Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      CyberdeckPageRoute<void>(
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
                CyberdeckLink(
                  label: Text('Back to library'),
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
