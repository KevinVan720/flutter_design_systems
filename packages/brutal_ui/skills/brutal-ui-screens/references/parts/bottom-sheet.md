# Bottom sheet: `showBrutalSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showBrutalSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showBrutalActionSheet`](action-sheet.md) for a few commands on one item.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalSheet<T>(…)` gives `Future<T?>`: Raises `builder`'s sheet (a `BrutalSheet`: a heavy rule over it, a header row of its title and a square close cell on a shared rule, a footer, a body of slivers).

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the contents of the sheet.
- `bool barrierDismissible = true`: Allows a press outside the sheet to close it.
- `double? dialogFrom = 600`

Used with it: [`BrutalButton`](button.md), [`BrutalSheet`](over-the-page.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('Delivery note'),
    onPressed: () => showBrutalSheet<void>(
      context: context,
      builder: (context) => BrutalSheet(
        title: const Text('Delivery note'),
        onClose: () => Navigator.pop(context),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
