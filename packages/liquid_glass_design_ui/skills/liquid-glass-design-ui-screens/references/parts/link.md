# Link: `GlassLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`GlassButton`](button.md) for something that happens on this screen.

## How it is made

`GlassLink(…)`

- `required VoidCallback? onPressed`: Called after a tap, Enter or Space.
- `required Widget child`: Its words, usually a `Text` with no colour of its own.
- `String? semanticLabel`: Where it goes, as a screen reader says it; its words when null.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.

Used with it: [`GlassPageRoute`](app-and-page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => GlassLink(
    onPressed: () => Navigator.of(context).push<void>(
      GlassPageRoute<void>(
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
                GlassLink(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to library'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    child: const Text('Reading guide'),
  );
}
```
