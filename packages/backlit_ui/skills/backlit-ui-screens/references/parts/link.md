# Link: `BacklitLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`BacklitButton`](button.md) for something that happens on this screen.

## How it is made

`BacklitLink(…)`

- `required VoidCallback? onPressed`: What a press does; null turns it off.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes focus when it appears.
- `String? semanticLabel`: What a screen reader hears in place of the words.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `required Widget child`: The words, usually a `Text`.

Used with it: [`BacklitPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => BacklitLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      BacklitPageRoute<void>(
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
                BacklitLink(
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
