# Link: `HyperLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`HyperButton`](button.md) for something that happens on this screen.

## How it is made

`HyperLink(…)`

- `required VoidCallback? onPressed`: Called when the link is pressed. Null disables it.
- `FocusNode? focusNode`: The focus node of the link.
- `bool autofocus = false`: Whether it takes the focus when it appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.
- `required Widget child`: The text of the link, usually a `Text`.

Used with it: [`HyperPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => HyperLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      HyperPageRoute<void>(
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
                HyperLink(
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
