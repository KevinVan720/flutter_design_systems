# Bottom sheet: `showSpectrumBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showSpectrumSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showSpectrumActionSheet`](action-sheet.md) for a few commands on one item.
- [`showSpectrumDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showSpectrumBottomSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the bottom of the window with a title, a content and buttons, and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the bottom of the sheet.
- `String? semanticLabel`
- `bool barrierDismissible = true`: Whether a tap outside closes the sheet.
- `bool showCloseButton = true`
- `List<double>? snapSizes`: The heights the sheet stops at, as fractions of the screen's height.
- `double maxWidth = 560`: The largest width on a wide screen.
- `double? dialogFrom = 600`

Used with it: [`SpectrumButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => SpectrumButton(
    onPressed: () => showSpectrumBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
