# Bottom sheet: `showBrutalSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showBrutalSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showBrutalActionSheet`](action-sheet.md) for a few commands on one item.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalSheet<T>(…)` gives `Future<T?>`: Shows the sheet of `builder`, usually a `BrutalSheet`, over a darker page.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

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
