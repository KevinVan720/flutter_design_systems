# Bottom sheet: `showExpressiveBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`ExpressiveSheet.show`](side-sheet.md) for details beside the page on a wide window.
- [`ExpressiveDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showExpressiveBottomSheet<T>(context, …)` gives `Future<T?>`: Shows `builder`'s content in a modal bottom sheet (Material's `showModalBottomSheet`, Compose's `ModalBottomSheet`), raised from code without a route of the app's router: the same scrim, sheet and back as `ExpressiveSheetPage`, on the root navigator by default.

- `BuildContext context`
- `required WidgetBuilder builder`: Builds the contents of the modal sheet.
- `bool skipPartiallyExpanded = false`: Opens the sheet fully expanded.
- `bool useRootNavigator = true`: Selects the navigator that presents the sheet.

Used with it: [`ExpressiveFilledButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('Delivery note'),
    onPressed: () => showExpressiveBottomSheet<void>(
      context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Delivery note'),
            const SizedBox(height: 12),
            const Text('Leave the parcel at the side door.'),
            const SizedBox(height: 12),
            ExpressiveFilledButton(
              child: Text('Done'),
              onPressed: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    ),
  );
}
```
