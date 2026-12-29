# Bottom sheet: `showCyberdeckBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showCyberdeckSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showCyberdeckActionSheet`](action-sheet.md) for a few commands on one item.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCyberdeckBottomSheet<T>(…)` gives `Future<T?>`: Shows `builder`'s content in a `CyberdeckSheet` standing on the shell's navigation bar only on phones (`< 600 px`)—covering any page footer below it, while toasts still keep clear of both—or as a centered `CyberdeckDialog` at tablet and desktop widths.

- `required BuildContext context`: The context the sheet opens over.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel, in capitals.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys along the sheet’s foot, the main one last.
- `bool barrierDismissible = true`: Whether a tap on the scrim closes the sheet.
- `List<double>? snapSizes`: Heights the sheet rests at, as shares of the screen.
- `double? initialSize`: The share of the screen the sheet opens at.
- `RawBottomSheetController? sheetController`: Opens, moves and closes the sheet from code.
- `bool enableDrag = true`: Whether the sheet follows a drag.

Used with it: [`CyberdeckButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton(
    onPressed: () => showCyberdeckBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
