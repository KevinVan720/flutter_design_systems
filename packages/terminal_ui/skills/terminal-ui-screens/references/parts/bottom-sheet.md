# Bottom sheet: `TermSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`TermSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showTermActionSheet`](action-sheet.md) for a few commands on one item.
- [`TermDialog`](dialog.md) for a question that has to be answered.

## How it is made

`TermSheet(…)`

- `Widget? title`: Heading inside the terminal panel.
- `required Widget child`: Contents of the panel.
- `List<Widget> actions = const []`: Its buttons, the strongest last.
- `Widget? footer = const TermCloseHint()`: Keyboard hint along the lower edge.
- `int cols = 64`: The most cells across it takes on a wide screen.

Used with it: [`TermButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => TermButton(
    label: Text('Delivery note'),
    onPressed: () => showTermSheet<void>(
      context: context,
      builder: (sheet) => TermSheet(
        title: Text('Delivery note'),
        actions: [
          TermButton(
            label: Text('Done'),
            onPressed: () => Navigator.pop(sheet),
          ),
        ],
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
