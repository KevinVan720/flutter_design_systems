# Link: `CarbonLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`CarbonButton`](button.md) for something that happens on this screen.

## How it is made

`CarbonLink(label, …)`

- `Widget label`: The text (a `Text` takes the body text style in the link's colour).
- `required VoidCallback? onPressed`: What a press does; null turns it off.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`CarbonPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => CarbonLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      CarbonPageRoute<void>(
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
                CarbonLink(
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
