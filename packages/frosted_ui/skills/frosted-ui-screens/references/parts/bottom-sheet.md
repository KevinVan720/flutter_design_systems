# Bottom sheet: `FrostedBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`FrostedSheet.showSide`](side-sheet.md) for details beside the page on a wide window.
- [`FrostedActionSheet`](action-sheet.md) for a few commands on one item.
- [`FrostedDialog`](dialog.md) for a question that has to be answered.

## How it is made

`FrostedBottomSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title; null shows only the close button.
- `List<Widget> actions = const []`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `VoidCallback? onClose`: Called by the close button; null closes the sheet.

Used with it: [`FrostedButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => FrostedButton(
    onPressed: () => showFrostedBottomSheet<void>(
      context,
      builder: (sheetContext) => FrostedBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
    child: Text('Delivery note'),
  );
}
```
