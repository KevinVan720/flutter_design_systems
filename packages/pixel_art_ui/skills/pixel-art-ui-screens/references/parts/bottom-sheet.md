# Bottom sheet: `showPixelBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showPixelSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showPixelActionSheet`](action-sheet.md) for a few commands on one item.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelBottomSheet<T>(…)` gives `Future<T?>`: Shows a `PixelSheet` holding `builder`'s content over a dithered scrim, rising in four frames (at once under Reduce Motion).

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel, beside its close key.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys along the sheet's foot, the main one last.
- `bool barrierDismissible = true`: Whether a press on the scrim closes it.
- `List<double>? snapSizes`
- `int maxWidth = 320`: Its widest on a wide screen, in art pixels.
- `double? dialogFrom = 600`

Used with it: [`PixelButton`](button.md), [`PixelText`](drawn-in-pixels.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => PixelButton(
    onPressed: () => showPixelBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const PixelText('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
