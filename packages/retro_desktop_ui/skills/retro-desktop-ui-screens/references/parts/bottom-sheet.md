# Bottom sheet: `RetroDesktopBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showRetroDesktopSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showRetroDesktopActionSheet`](action-sheet.md) for a few commands on one item.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.

## How it is made

`RetroDesktopBottomSheet(…)`

- `Widget? title`: Heading inside the sheet.
- `Widget? child`: Details shown below the heading.
- `List<Widget>? slivers`: Scrollable slivers displayed inside the sheet.
- `ScrollController? controller`
- `List<Widget> actions = const []`: The actions displayed after the content.
- `VoidCallback? onClose`: Handles the close button.
- `String? closeLabel`: Overrides the accessible name of the close action.
- `bool inPlace = false`: An external presenter owns the height, keyboard and safe-area insets.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('Delivery note'),
      onPressed: () => showRetroDesktopBottomSheet<void>(
        context,
        builder: (_) => const RetroDesktopBottomSheet(
          title: Text('Delivery note'),
          child: Text('Leave the parcel at the side door.'),
        ),
      ),
    ),
  );
}
```
