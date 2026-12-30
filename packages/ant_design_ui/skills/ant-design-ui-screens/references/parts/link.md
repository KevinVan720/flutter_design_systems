# Link: `AntLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`AntButton`](button.md) for something that happens on this screen.

## How it is made

`AntLink(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `bool danger = false`: Whether it leads to something that can't be taken back: red.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader says in place of its words.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `required Widget child`: The words.

Used with it: [`AntPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => AntLink(
    child: const Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      AntPageRoute<void>(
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
                AntLink(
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
