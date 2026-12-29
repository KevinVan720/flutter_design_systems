# Bottom sheet: `Fluent2BottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`Fluent2Sheet`](side-sheet.md) for details beside the page on a wide window.
- [`showFluent2ActionSheet`](action-sheet.md) for a few commands on one item.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`Fluent2BottomSheet(…)`

- `required Widget child`: Details shown below the heading.
- `Widget? title`: Heading inside the sheet.
- `List<Widget> actions = const []`: The acts at its foot, the primary last.
- `VoidCallback? onClose`: Handles the close button.

Used with it: [`Fluent2Button`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    onPressed: () => showFluent2BottomSheet<void>(
      context,
      builder: (sheetContext) => Fluent2BottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
    child: Text('Delivery note'),
  );
}
```
