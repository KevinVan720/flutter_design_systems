# Bottom sheet: `showWeBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showWeSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showWeActionSheet`](action-sheet.md) for a few commands on one item.
- [`showWeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWeBottomSheet<T>(…)` gives `Future<T?>`: Shows what `builder` builds on a `WeSheet` that comes up over the page's foot.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the foot of the sheet.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.
- `bool barrierDismissible = true`: Whether a tap outside closes it.
- `bool showCloseButton = true`: Whether the close button stands beside the title.
- `bool flush = false`: Whether the content reaches to its edges, as a list does.
- `List<double>? snapSizes`: Heights the sheet rests at, as fractions of the screen.
- `double maxWidth = 480`: The widest the sheet grows on a large screen.

Used with it: [`WeButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => WeButton(
    onPressed: () => showWeBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
