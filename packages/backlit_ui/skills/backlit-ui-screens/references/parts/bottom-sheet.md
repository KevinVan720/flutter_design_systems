# Bottom sheet: `showBacklitBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showBacklitSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showBacklitActionSheet`](action-sheet.md) for a few commands on one item.
- [`showBacklitDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBacklitBottomSheet<T>(…)` gives `Future<T?>`: Shows what `builder` builds on a `BacklitSheet` that rises from the window's foot.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the foot of the sheet.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.
- `bool barrierDismissible = true`: Whether a tap outside closes it.
- `bool showCloseButton = true`: Whether the close button stands beside the title.
- `List<double>? snapSizes`: Heights the sheet rests at, as fractions of the screen.
- `double maxWidth = 640`: The widest the sheet grows on a large screen.
- `double? dialogFrom = 600`

Used with it: [`BacklitButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => BacklitButton(
    onPressed: () => showBacklitBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
