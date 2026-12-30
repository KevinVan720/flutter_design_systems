# Bottom sheet: `TermSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`TermSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showTermActionSheet`](action-sheet.md) for a few commands on one item.
- [`TermDialog`](dialog.md) for a question that has to be answered.

## How it is made

`TermSheet(…)`

- `Widget? title`: Its title.
- `required Widget child`: Its content.
- `List<Widget> actions = const []`: Its buttons, the main one last.
- `Widget? footer = const TermCloseHint()`: The text in the bottom of the frame; it says "esc close" in the app's language if you give none.
- `int cols = 64`: Its greatest width, in cells.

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
