# Bottom sheet: `showPixelBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showPixelSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showPixelActionSheet`](action-sheet.md) for a few commands on one item.
- [`PixelDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showPixelBottomSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the bottom of the window, with the content of `builder`.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `String? semanticLabel`: The name of the sheet for a screen reader.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `List<double>? snapSizes`: The heights the sheet can stop at, as fractions of the screen's height.
- `int maxWidth = 320`: The largest width of the sheet on a wide screen, in art pixels.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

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
