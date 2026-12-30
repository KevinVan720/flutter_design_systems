# Link: `LedgerMoreLink`

A link is text that takes people somewhere else.

**Use it** for a page, a file or a place, named in the words of the link.

**Use instead:**

- [`LedgerButton`](button.md) for something that happens on this screen.

## How it is made

`LedgerMoreLink(child, …)`

- `Widget child`: Destination name shown to the reader.
- `required VoidCallback? onTap`: Opens the guide or returns to the library.
- `String? semanticLabel`: The name for a screen reader; null reads the text.

Used with it: [`LedgerPageRoute`](page.md).

## Read the guide

Follow Reading guide to its own screen. Use Back to library to return and follow the link again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  @override
  Widget build(BuildContext context) => LedgerMoreLink(
    Text('Reading guide'),
    onTap: () => Navigator.of(context).push<void>(
      LedgerPageRoute<void>(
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
                LedgerMoreLink(
                  Text('Back to library'),
                  onTap: () => Navigator.of(context).pop(),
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
