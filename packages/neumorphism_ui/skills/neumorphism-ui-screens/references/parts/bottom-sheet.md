# Bottom sheet: `NeumorphicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showNeumorphicSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showNeumorphicActionSheet`](action-sheet.md) for a few commands on one item.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`NeumorphicBottomSheet(…)`

- `Widget? title`: Heading inside the sheet.
- `Widget? child`: Details shown below the heading.
- `List<Widget>? slivers`: Scroll slivers used instead of a single child.
- `ScrollController? controller`: An optional externally owned sheet scroll controller.
- `List<Widget> actions = const []`: The actions presented in the sheet footer, laid out as a `NeumorphicDialog`'s.
- `VoidCallback? onClose`: Handles the close button.
- `String? closeLabel`: The accessible label for the close action; null uses localizations.
- `bool showClose = true`: Whether to show the close action.
- `bool inPlace = false`: An external presenter owns height, safe insets and dragging.

Used with it: [`NeumorphicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => NeumorphicButton(
    child: Text('Delivery note'),
    onPressed: () => showNeumorphicBottomSheet<void>(
      context,
      builder: (sheetContext) => NeumorphicBottomSheet(
        title: Text('Delivery note'),
        onClose: () => Navigator.pop(sheetContext),
        child: const Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
