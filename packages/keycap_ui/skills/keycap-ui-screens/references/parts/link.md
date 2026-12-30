# Link: `KeycapLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`KeycapButton`](button.md) for something that happens on this screen.

## How it is made

`KeycapLink(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget child`: The text, usually a `Text`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `String? semanticLabel`: The name for a screen reader; `child` when null.

Used with it: [`KeycapPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => KeycapLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      KeycapPageRoute<void>(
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
                KeycapLink(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to library'),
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
