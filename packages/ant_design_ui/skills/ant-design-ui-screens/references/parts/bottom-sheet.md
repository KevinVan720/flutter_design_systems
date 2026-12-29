# Bottom sheet: `showAntPopup`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showAntDrawer`](side-sheet.md) for details beside the page on a wide window.
- [`showAntActionSheet`](action-sheet.md) for a few commands on one item.
- [`showAntModal`](dialog.md) for a question that has to be answered.

## How it is made

`showAntPopup<T>(…)` gives `Future<T?>`: Shows what `builder` builds on an `AntPopup` that rises from the window's foot.

- `required BuildContext context`: The context of the page it opens over.
- `required WidgetBuilder builder`: Builds what is in it.
- `String? semanticLabel`: Its name for a screen reader.
- `bool barrierDismissible = true`: Whether a tap outside or a drag down closes it.
- `bool showCloseButton = true`: Whether a cross closes it.

Used with it: [`AntButton`](icon-button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntPopup<void>(
      context: context,
      semanticLabel: 'Delivery note',
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 48, 32),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
    child: const Text('Delivery note'),
  );
}
```
