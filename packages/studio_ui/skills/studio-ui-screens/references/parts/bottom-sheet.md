# Bottom sheet: `showStudioBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showStudioSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showStudioActionSheet`](action-sheet.md) for a few commands on one item.
- [`StudioDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStudioBottomSheet<T>(…)` gives `Future<T?>`: Shows a `StudioSheet` at the bottom of the screen and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `String? title`: The title of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

Used with it: [`StudioButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:studio_ui/studio_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => StudioButton(
    Text('Delivery note'),
    onPressed: () => showStudioBottomSheet<void>(
      context: context,
      title: 'Delivery note',
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
