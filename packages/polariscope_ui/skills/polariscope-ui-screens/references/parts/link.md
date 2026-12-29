# Link: `PolariscopeLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`PolariscopeButton`](button.md) for something that happens on this screen.

## How it is made

`PolariscopeLink(…)`

- `required VoidCallback? onPressed`: What a press does; null turns it off.
- `required Widget child`: The words, usually a `Text`.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it appears.
- `String? semanticLabel`: What a screen reader hears in place of the words.

Used with it: [`PolariscopePageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      PolariscopePageRoute<void>(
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
                PolariscopeLink(
                  child: const Text('Back to library'),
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
