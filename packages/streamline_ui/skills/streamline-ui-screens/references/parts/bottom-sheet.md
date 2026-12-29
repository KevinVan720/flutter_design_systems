# Bottom sheet: `showStreamlineBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showStreamlineSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showStreamlineActionSheet`](action-sheet.md) for a few commands on one item.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStreamlineBottomSheet<T>(…)` gives `Future<T?>`: Shows a `StreamlineSheet` built by `builder`, rising from the foot over a darkened page; drag it down, tap outside or press Escape to close it.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close key beside it.
- `List<Widget> footer = const []`: Keys at the foot of the sheet.
- `String? semanticLabel`
- `bool barrierDismissible = true`: Whether a tap outside closes it.
- `List<double>? snapSizes`: Heights the sheet rests at, as fractions of the screen.
- `double maxWidth = 640`: The widest the sheet grows on a large screen.
- `double? dialogFrom = 600`

Used with it: [`StreamlineButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton(
    onPressed: () => showStreamlineBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
