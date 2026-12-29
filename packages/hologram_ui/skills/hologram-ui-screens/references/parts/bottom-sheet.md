# Bottom sheet: `showHologramBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showHologramSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showHologramActionSheet`](action-sheet.md) for a few commands on one item.
- [`showHologramDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showHologramBottomSheet<T>(…)` gives `Future<T?>`: Opens a `HologramSheet` of `builder`'s content from the foot of the window, over the dialog's scrim.

- `required BuildContext context`: Where it opens.
- `required WidgetBuilder builder`: Builds what the sheet holds.
- `Widget? title`: Its title, over what it holds.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys at its foot.
- `bool barrierDismissible = true`
- `List<double>? snapSizes`: The heights it rests at, as shares of the window.
- `double maxWidth = 640`: Its widest, centred on a wide window.
- `double? dialogFrom = 600`

Used with it: [`HologramButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => HologramButton(
    onPressed: () => showHologramBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
