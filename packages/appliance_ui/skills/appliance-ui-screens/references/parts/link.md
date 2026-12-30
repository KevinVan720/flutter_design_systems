# Link: `ApplianceLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`ApplianceButton`](button.md) for something that happens on this screen.

## How it is made

`ApplianceLink(label, …)`

- `Widget label`: The label: a `Text` or any widget.
- `required VoidCallback? onPressed`: Called when pressed; null disables it, without the line.
- `FocusNode? focusNode`: The focus node; null creates one.

Used with it: [`AppliancePageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => ApplianceLink(
    Text('Reading guide'),
    onPressed: () => Navigator.of(context).push<void>(
      AppliancePageRoute<void>(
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
                ApplianceLink(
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
