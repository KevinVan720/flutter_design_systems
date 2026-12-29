# Link: `NothingLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`NothingButton`](button.md) for something that happens on this screen.

## How it is made

`NothingLink(…)`

- `required VoidCallback? onPressed`: Called when the link is pressed. Null disables it.
- `FocusNode? focusNode`: The focus node of the link.
- `bool autofocus = false`: Whether it takes the focus when it appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `required Widget child`: The text of the link, usually a `Text`.

Used with it: [`NothingPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => NothingLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      NothingPageRoute<void>(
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
                NothingLink(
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
