# Link: `Fluent2Link`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`Fluent2Button`](button.md) for something that happens on this screen.

## How it is made

`Fluent2Link(text, …)`

- `Widget text`: The text.
- `required VoidCallback? onPressed`: Called when pressed; null disables the link.
- `Fluent2LinkAppearance appearance = Fluent2LinkAppearance.brand`: The colour: brand or subtle.
- `bool inline = false`: Whether it is in a sentence.
- `int? maxLines`: The most lines; no limit when null.
- `String? semanticLabel`: The name for a screen reader; `text` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2LinkAppearance`: `brand`, `subtle`

Used with it: [`Fluent2PageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Link(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      Fluent2PageRoute<void>(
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
                Fluent2Link(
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
